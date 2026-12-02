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

  def test_local_config_overrides_example_and_retains_other_defaults
    File.write(
      File.join(@directory, "Vagrantfile.local.example"),
      "ALLOW_REMOTE = true\nEXAMPLE_DEFAULT = 'retained'\n"
    )
    File.write(File.join(@directory, "Vagrantfile.local"), "ALLOW_REMOTE = false\n")

    assert_equal "false retained", loaded_allow_remote
  end

  private

  def loaded_allow_remote
    script = <<~RUBY
      module Vagrant
        def self.configure(*)
        end
      end
      load ARGV.fetch(0)
      puts [ALLOW_REMOTE, (EXAMPLE_DEFAULT if defined?(EXAMPLE_DEFAULT))].compact.join(" ")
    RUBY
    output, error, status = Open3.capture3(
      RbConfig.ruby, "-e", script, File.join(@directory, "Vagrantfile")
    )
    assert status.success?, error
    output.strip
  end
end
