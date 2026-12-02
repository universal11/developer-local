require "fileutils"
require "minitest/autorun"
require "open3"
require "tmpdir"

class LocalConfigTest < Minitest::Test
  def setup
    @directory = Dir.mktmpdir
    FileUtils.cp File.expand_path("../Vagrantfile", __dir__), @directory
    FileUtils.cp File.expand_path("../Vagrantfile.local.example", __dir__), @directory
  end

  def teardown
    FileUtils.remove_entry @directory
  end

  def test_loads_example_when_local_config_is_absent
    File.write(File.join(@directory, "Vagrantfile.local.example"), "ALLOW_REMOTE = true\n")

    assert_equal "true", loaded_allow_remote
  end

  def test_local_config_takes_precedence_over_example
    File.write(File.join(@directory, "Vagrantfile.local.example"), "ALLOW_REMOTE = true\n")
    File.write(File.join(@directory, "Vagrantfile.local"), "ALLOW_REMOTE = false\n")

    assert_equal "false", loaded_allow_remote
  end

  private

  def loaded_allow_remote
    script = <<~RUBY
      module Vagrant
        def self.configure(*)
        end
      end
      load ARGV.fetch(0)
      puts ALLOW_REMOTE
    RUBY
    output, error, status = Open3.capture3(
      RbConfig.ruby, "-e", script, File.join(@directory, "Vagrantfile")
    )
    assert status.success?, error
    output.strip
  end
end
