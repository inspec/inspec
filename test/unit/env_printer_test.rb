require 'helper'
require 'inspec/env_printer'

describe Inspec::EnvPrinter do
  it 'renders shell completion commands from the ERB template' do
    command_info = Struct.new(:usage, :description)
    compliance_commands = Class.new do
      define_singleton_method(:all_commands) do
        { 'login' => command_info.new('login', 'Log in') }
      end
    end
    command_class = Class.new do
      define_singleton_method(:all_commands) do
        { 'exec' => command_info.new('exec PROFILE', 'Execute a profile') }
      end
      define_singleton_method(:subcommand_classes) do
        { 'compliance' => compliance_commands }
      end
    end

    printer = Inspec::EnvPrinter.new(command_class, 'bash')
    stdout, stderr = capture_io do
      error = _ { printer.print_and_exit! }.must_raise SystemExit
      _(error.status).must_equal 0
    end

    _(stderr).must_be_empty
    _(stdout).must_include 'local _inspec_top_level_commands="exec"'
    _(stdout).must_include 'local _inspec_compliance_commands="login"'
  end
end
