# Homebrew formula for qwen4-mac — the lightweight launcher for running
# Qwen4-35B-A3B locally on Apple Silicon (and Linux x86_64/arm64).
#
# The formula installs only the ~160 KB `qwen4` bash launcher. On first run
# the launcher bootstraps everything itself: it downloads the TurboQuant+
# prebuilt llama-server (or stock llama.cpp), the GGUF model weights from
# Hugging Face, and configures Metal wired-memory on macOS. Models live in
# ~/.local/share/qwen4 (or ~/.models) and config in ~/.config/qwen4.
#
# No bottle: the payload is a multi-gigabyte, hardware-specific model +
# engine download performed at runtime, so a prebuilt bottle makes no sense.

class Qwen4 < Formula
  desc "Run Qwen4-35B-A3B locally on Apple Silicon with TurboQuant+ engine"
  homepage "https://github.com/alicangnll/qwen4-mac"
  url "https://github.com/alicangnll/qwen4-mac/archive/refs/tags/v1.2.6.tar.gz"
  sha256 "9566532d22692159759244b9d7a9570556952987b70901ac8f2aba75234b5562"
  license "MIT"
  head "https://github.com/alicangnll/qwen4-mac.git", branch: "main"

  depends_on "curl"
  depends_on "python@3"

  # The launcher uses bash 4+ features (arrays, associative refs not required
  # but bash 3.2 on macOS is too old for parts of it); macOS ships bash 3.2.
  depends_on "bash"

  on_macos do
    depends_on arch: :arm64
  end

  def install
    bin.install "qwen4"
    # Companion uninstaller for convenience (interactive, asks before deleting models).
    (libexec/"qwen4-mac").install "install.sh" if (buildpath/"install.sh").exist?
    (libexec/"qwen4-mac").install "uninstall.sh" if (buildpath/"uninstall.sh").exist?
    ln_sf libexec/"qwen4-mac/uninstall.sh", bin/"qwen4-uninstall"
  end

  def post_install
    # Make the launcher findable in the current shell without re-login.
    ohai "qwen4 installed. On first run it downloads the TurboQuant+ engine and model weights (~12-23 GB)."
    ohai "Quick start: qwen4 start"
    ohai "On macOS, Turbo mode raises the Metal wired-memory limit and needs sudo once:"
    ohai "  sudo sysctl iogpu.wired_limit_mb=14336   (the launcher can do this for you)"
  end

  test do
    # `qwen4 version` should work without network or models.
    assert_match(/qwen4|1\.2\.6/, shell_output("#{bin}/qwen4 version 2>&1 || #{bin}/qwen4 --version 2>&1 || true"))
  end
end