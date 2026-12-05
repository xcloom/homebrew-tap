# Homebrew formula for XCLoom v0.11.1.

require "json"
require "open3"

class Xcloom < Formula
  desc "Build, preview, hot-reload, sign, verify, and ship Apple-platform apps"
  homepage "https://xcloom.dev"
  version "0.11.1"
  # Core local engine is FSL-1.1-ALv2 (converts to Apache-2.0 after two years);
  # skills/ is Apache-2.0. See docs/licensing.md.
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-apple-darwin.tar.gz"
      sha256 "af8331a474d76047624df17c3443c6af3148056b719a1fb72f78ee5405cd9675"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-apple-darwin.tar.gz"
      sha256 "ef46259f951aecf2656b5dd45edcce9c093a33c47ac281704cce26af93fc4c83"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e339eeac79a28e805ab32999a3c18666c945b6a14ae3f6780b0268c3e41c4ee1"
    end

    on_intel do
      url "https://github.com/xcloom/xcloom/releases/download/v#{version}/xcloom-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "53438174ad1892d60807dc95ec56b9a07ba2f2e91a8426dcf326cf12f421817b"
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
