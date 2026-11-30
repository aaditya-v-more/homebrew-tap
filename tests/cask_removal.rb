# frozen_string_literal: true

# On macOS with the Command Line Tools, run
# HOMEBREW_NO_INSTALL_FROM_API=1 brew ruby tests/cask_removal.rb
require "English"
require "cask/cask_loader"
require "securerandom"
require "timeout"
require "tmpdir"

def with_running_copy(appdir, name)
  executable = appdir/"#{name}.app/Contents/MacOS/#{name}"
  executable.dirname.mkpath
  IO.popen(["/usr/bin/cc", "-x", "c", "-", "-o", executable.to_s], "w") do |compiler|
    compiler.puts "#include <unistd.h>", "int main(void) { sleep(120); return 0; }"
  end
  raise "Could not compile fixture" unless $CHILD_STATUS.success?

  # A relative launch exercises the case where ps does not report an absolute path.
  process = Process.detach(spawn("./#{name}", chdir: executable.dirname))
  Timeout.timeout(5) do
    loop do
      raise "Fixture exited at startup" unless process.alive?
      break if IO.popen(["/usr/bin/pgrep", "-x", name], &:read).lines.map(&:to_i).include?(process.pid)

      sleep 0.05
    end
  end
  yield process, executable
ensure
  if process&.alive?
    Process.kill("TERM", process.pid)
    process.join
  end
end

def run_removal(uninstall)
  Cask::Artifact::AbstractUninstall.dispatch_directives([uninstall], command: SystemCommand)
end

def check_removal(product)
  # Substitute the app name, process name, token and bundle ID before loading the cask.
  name = "Brew#{product[0]}#{SecureRandom.hex(5)}"
  system("/usr/bin/pgrep", "-qx", name)
  raise "Fixture process name is unavailable" if $CHILD_STATUS.exitstatus != 1

  source = (Pathname(__dir__).parent/"Casks/#{product.downcase}.rb").read
  source = source.gsub(product, name).gsub(product.downcase, name.downcase)
  Dir.mktmpdir("cask-removal-") do |dir|
    root = Pathname(dir).realpath
    appdir = root/"Managed Applications"
    config = Cask::Config.new(explicit: { appdir: appdir.to_s })
    cask = Cask::CaskLoader.from_content(source, config: config)
    raise "Unexpected appdir" if cask.config.appdir != appdir

    uninstall = cask.artifacts.grep(Cask::Artifact::Uninstall).fetch(0)
    with_running_copy(root/"Manual Applications", name) do |other|
      with_running_copy(appdir, name) do |managed, executable|
        yield uninstall, managed, executable
      end
      run_removal(uninstall)
      raise "#{product} removal terminated the manual copy" unless other.alive?
    end
  end
  puts "PASS #{product} removal"
end

check_removal("Handspan") do |uninstall, managed|
  run_removal(uninstall)
  raise "Managed Handspan is still running" unless managed.join(1)
  raise "Expected TERM for managed Handspan" if managed.value.termsig != Signal.list.fetch("TERM")
end

check_removal("Lingveil") do |uninstall, managed, executable|
  raise "Unexpected bundle-wide quit or signal" if uninstall.directives.values_at(:quit, :signal).flatten.compact.any?

  begin
    run_removal(uninstall)
    raise "Lingveil removal proceeded while the managed copy was running"
  rescue ErrorDuringExecution => e
    name = executable.basename
    message = "#{name} is using #{executable}. Choose Quit #{name} in that copy and retry."
    raise if e.exitstatus != 1
    raise unless e.output.include?([:stderr, "#{message}\n"])
    raise "Lingveil removal terminated the managed copy" unless managed.alive?
  end
end
