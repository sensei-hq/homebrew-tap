# Homebrew formula for the Sensei CLI tools.
# Installs: senseid (daemon), sensei (CLI), sensei-mcp (MCP server)
#
#   brew install sensei-hq/tap/sensei
#
# Binaries come from the public, binaries-only sensei-hq/sensei-releases repo.
# The source repo is private, so there is no --HEAD (source) install (#538);
# developers build with `make install`.

class Sensei < Formula
  desc "AI development intelligence — CLI, daemon, and MCP server"
  homepage "https://sensei-hq.com/sensei"
  version "0.29.14"

  # Release archives built by GitHub Actions (release.yml).
  # Each tarball contains a single directory named after the artifact
  # (e.g. sensei-macos-arm64/) holding senseid, sensei, and sensei-mcp.
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/sensei-macos-arm64.tar.gz"
    sha256 "e4ad92c03373d2f8789b54f08bfbc74206b4efd9fd7b693c9435cff35d878dfd"
  elsif OS.mac? && Hardware::CPU.intel?
    url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/sensei-macos-x86_64.tar.gz"
    sha256 "eddda54b566e081a4313f1317f18aea7011dcfb78fce23189ec58ca4ce5277d6"
  elsif OS.linux? && Hardware::CPU.arm?
    url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/sensei-linux-arm64.tar.gz"
    sha256 "3a5fd54c87303d7ef5205f5203baf97ee8db3d1603586fc328a4099231998a8e"
  else
    url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/sensei-linux-x86_64.tar.gz"
    sha256 "1c7e4d26fb3b4f00bbbfe4fc26f9e90f677ecd49d2b1b5b3ef1de7048d9c2e36"
  end

  # Runtime dep — sensei pins postgresql@17 so dev and prod use the same major.
  depends_on "postgresql@17"

  def install
    # Binaries live in the platform-specific subdirectory inside the tarball.
    arch_dir = Dir["*/"].first || ""
    bin.install "#{arch_dir}sensei"
    bin.install "#{arch_dir}senseid"
    bin.install "#{arch_dir}sensei-mcp"

    # Adhoc codesign on macOS so the Tauri sidecar can spawn them.
    # (macOS Sequoia Code Signing Monitor at level 2 requires this.)
    if OS.mac?
      %w[senseid sensei sensei-mcp].each do |name|
        system "codesign", "--sign", "-", "--options", "runtime", "--force",
               bin/name
      end
    end
  end

  def post_install
    (Pathname.new(Dir.home) / ".sensei").mkpath
  end

  service do
    run [opt_bin/"senseid"]
    keep_alive true
    log_path var/"log/sensei.log"
    error_log_path var/"log/sensei.error.log"
    working_dir Dir.home
    environment_variables HOME: Dir.home, PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin"
  end

  def caveats
    <<~EOS
      Installed sensei binaries (port 7744, db sensei, dir ~/.sensei/).

      Start the daemon:

        brew services start sensei   # managed by launchd, restarts on crash
        # or, for a foreground process:
        sensei start

      Configure sensei for your AI coding platform:

        sensei install --acp claude-code   # or cursor, windsurf
        sensei scan ~/Developer            # scan and index your repos

      Before uninstalling:

        sensei stop
        sensei uninstall

      Note: Homebrew formulas have no uninstall hook, so this step is manual.
    EOS
  end

  test do
    system "#{bin}/sensei", "--version"
  end
end
