class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app"
  version "2.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.1.0/fud-ai-macos-arm64.tar.gz"
      sha256 "c13df3291f853e4ca58cc46fea3e75f68efb7258b0b3bad61be97fe8048613bf"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.1.0/fud-ai-macos-x64.tar.gz"
      sha256 "c17756b5ba18737ea4df760115f7c9b3a3b365f36dd9a8b4ad915924a0fe4a92"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.1.0/fud-ai-linux-arm64.tar.gz"
      sha256 "a94c028ede174ccd5c05d4586b38519adac5265f188d4249bf69a37accec1882"
    end
    on_intel do
      url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.1.0/fud-ai-linux-x64.tar.gz"
      sha256 "b1db194a8c8fd860b4b7018bdce3b76dd739c5d2f9deb76582dc4a2ea339b1cb"
    end
  end

  deny_network_access!

  def install
    bin.install "fud-ai"
    generate_completions_from_executable(bin/"fud-ai", "completions")
  end

  def caveats
    <<~EOS
      Open Fud AI with:
        fud-ai web    in your browser
        fud-ai tui    in this terminal

      To use the diary on your phone, open Settings > Connect to Computer in the
      app, turn it on and run:
        fud-ai connect

      Add `fud-ai` to your AI app as a local (stdio) MCP server. In Claude Code:
        claude mcp add --scope user fud-ai -- fud-ai
    EOS
  end

  test do
    requests = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    replies = pipe_output(bin/"fud-ai", requests, 0).lines.map { |line| JSON.parse(line) }
    replies.sort_by! { |reply| reply["id"] }

    assert_equal version.to_s, replies.first.dig("result", "serverInfo", "version")
    tools = replies.last.dig("result", "tools").map { |tool| tool["name"] }
    assert_includes tools, "connect_phone"
    assert_includes tools, "log_meal"
  end
end
