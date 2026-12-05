# Homebrew formula for XCLoom v0.10.8.

require "json"
require "open3"

class Xcloom < Formula
  desc "Build, preview, hot-reload, sign, verify, and ship Apple-platform apps"
  homepage "https://xcloom.dev"
  version "0.10.8"
  # Core local engine is FSL-1.1-ALv2 (converts to Apache-2.0 after two years);
  # skills/ is Apache-2.0. See docs/licensing.md.
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-apple-darwin.tar.gz"
      sha256 "084ec979e400599e352613160b2a958b7a23c37abf1fda83b6de6c37f30253e7"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-apple-darwin.tar.gz"
      sha256 "90511d4dd62e5df0ea0e8c92e612a18f682577e377ce339601c95d743a10e193"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "87096772e464146007b1357433df680dbcb8d539ef7cf84c72316e55e077ad1f"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4a013698e8ae3c948b60c968e8873632a962385a17677917d6b911694e114e4a"
    end
  end

  def install
    bin.install "xcloom"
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
