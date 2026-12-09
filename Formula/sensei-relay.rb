# Homebrew formula for the Relay service.
# Installs: relayd (service daemon), relay (fleet CLI), relay-mcp (lane MCP server)
#
#   brew install sensei-hq/tap/sensei-relay
#
# Binaries come from the public, binaries-only sensei-hq/sensei-relay-releases
# repo. The source repo is private; developers build with cargo.
#
# v0.1.0 ships macOS arm64 only; Intel and Linux bottles follow.

class SenseiRelay < Formula
  desc "Relay service — fleet daemon and CLI for running agents across machines"
  homepage "https://github.com/sensei-hq/relay"
  version "0.1.2"

  depends_on arch: :arm64
  depends_on :macos

  url "https://github.com/sensei-hq/sensei-relay-releases/releases/download/v#{version}/sensei-relay-macos-arm64.tar.gz"
  sha256 "ec372080e7e56aa5fc036261b8951d96dbd932f6067675d878615b23f512adb8"

  # Runtime dep — relayd needs a reachable Postgres; a local one keeps
  # `relayd configure` to localhost working out of the box.
  depends_on "postgresql@17"

  def install
    # Binaries live in the platform-specific subdirectory inside the tarball.
    arch_dir = Dir["*/"].first || ""
    bin.install "#{arch_dir}relay"
    bin.install "#{arch_dir}relayd"
    bin.install "#{arch_dir}relay-mcp"

    # Adhoc codesign on macOS (Sequoia Code Signing Monitor wants this).
    if OS.mac?
      %w[relayd relay relay-mcp].each do |name|
        system "codesign", "--sign", "-", "--options", "runtime", "--force",
               bin/name
      end
    end
  end

  def post_install
    (Pathname.new(Dir.home) / ".relay").mkpath
  end

  service do
    run [opt_bin/"relayd"]
    keep_alive true
    log_path var/"log/relayd.log"
    error_log_path var/"log/relayd.error.log"
    working_dir Dir.home
    environment_variables HOME: Dir.home, PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin"
  end

  def caveats
    <<~EOS
      Installed relayd (port 7745), the relay CLI, and relay-mcp.

      Configure first (the daemon refuses to boot without a database):

        relayd configure --database-url postgresql://localhost:5432/relay

      Then start the service:

        brew services start sensei-relay   # managed by launchd, restarts on crash

      Day to day: relayd status | relayd logs | relayd restart.
      Before uninstalling: brew services stop sensei-relay
      (Homebrew formulas have no uninstall hook, so this step is manual).
    EOS
  end

  test do
    system "#{bin}/relayd", "--version"
    assert_path_exists bin/"relay-mcp"
  end
end
