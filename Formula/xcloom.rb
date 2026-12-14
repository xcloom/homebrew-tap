# Homebrew formula for XCLoom v0.13.2.

require "json"
require "open3"

class Xcloom < Formula
  desc "Build, preview, hot-reload, sign, verify, and ship Apple-platform apps"
  homepage "https://xcloom.dev"
  version "0.13.2"
  # Core local engine is FSL-1.1-ALv2 (converts to Apache-2.0 after two years);
  # skills/ is Apache-2.0. See docs/licensing.md.
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-apple-darwin.tar.gz"
      sha256 "37c5e8e49704c35beba501f57b9402d5b1ffa2c56ea992f6c5f3b416966aa90b"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-apple-darwin.tar.gz"
      sha256 "7a7225535cb85b7c383cbc90c8851cf01dee1ddc007e96eed6fb2cbe3c0b6c38"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4e880ec094de9962d8003851862d9ecbf3c239ba72f627e415914b44c1637e29"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "7f82b10d158d5c9b55d4201dc471bafa8c85bf8fad3cc92361d8267ef15a9018"
    end
  end

  def install
    bin.install "xcloom"
    pkgshare.install "runtime" if Dir.exist?("runtime/ios")
    doc.install "NOTICE" if File.exist?("NOTICE")
    prefix.install "LICENSE" if File.exist?("LICENSE")
    prefix.install "LICENSE-FSL-1.1-ALv2" if File.exist?("LICENSE-FSL-1.1-ALv2")
    prefix.install "LICENSE-APACHE" if File.exist?("LICENSE-APACHE")
    (prefix/"skills").install "skills/LICENSE-APACHE" if File.exist?("skills/LICENSE-APACHE")
    generate_completions_from_executable(bin/"xcloom", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xcloom --version")
    doctor_json, status = Open3.capture2(bin/"xcloom", "doctor", "--json")
    assert_includes [0, 1], status.exitstatus
    parsed = JSON.parse(doctor_json)
    assert_kind_of Hash, parsed
    assert parsed.key?("ok") && parsed.key?("host_tools")
  end
end
