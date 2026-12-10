# Homebrew formula for XCLoom v0.12.1.

require "json"
require "open3"

class Xcloom < Formula
  desc "Build, preview, hot-reload, sign, verify, and ship Apple-platform apps"
  homepage "https://xcloom.dev"
  version "0.12.1"
  # Core local engine is FSL-1.1-ALv2 (converts to Apache-2.0 after two years);
  # skills/ is Apache-2.0. See docs/licensing.md.
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-apple-darwin.tar.gz"
      sha256 "9ff259350016d346e8b359a13e31a41612b4e3577056f7e39a6580ec7bda26b9"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-apple-darwin.tar.gz"
      sha256 "b8050df1b8ca14156eba597e587df2115a61f53ba5581fbaa0133f7e0734441f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9b11b038acc4518c613fec514126cc6ba632a767136efdf176c2cc1ef9a3e0ab"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2db8b36cfd2331884a84221d377055aa2e1b62800fec8c883df03635ecf27fa1"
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
