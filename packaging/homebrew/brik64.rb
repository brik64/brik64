# TEMPLATE for a future tap brik64/homebrew-tap.
# The download URL is TEMPORARY. The sha256 is a placeholder.
# This file does not create the tap repository.
class Brik64 < Formula
  desc "Software Logic Evidence Infrastructure"
  homepage "https://brik64.tech"
  url "https://example.invalid/brik64/download/TEMPORARY/brik64-macos-arm64"
  version "0.1.0"
  sha256 "TEMPORARY"

  def install
    bin.install "brik64"
  end
end
