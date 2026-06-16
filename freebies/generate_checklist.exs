#!/usr/bin/env elixir

defmodule Checklist do
  @repo_root Path.expand("..", __DIR__)
  @output Path.join([@repo_root, "timelessrelic.com", "public", "freebies", "checklist-hire-ai-agent-securely.pdf"])
  @logo Path.join([@repo_root, "design", "logo-one-line-white.png"])

  @items [
    {"Have all your infrastructure as code",
     "AI LLMs shine at handling text."},
    {"No secrets or API keys in the repository",
     nil},
    {"Easy and fast way to rotate all your secrets",
     "In case of leak."},
    {"Backup of your data",
     "Ideally more than once a day."},
    {"A well defined and tested Disaster Recovery Plan",
     nil},
    {"Access / audit logs",
     nil},
    {"Least privilege for the agent",
     "It should only have access to what it strictly needs — read-only where possible, scoped API keys, no cross-system admin rights."},
    {"Limit what data the agent can see",
     "Don't connect it to your whole database if it only needs one table."},
    {"Human in the loop for high-stakes or irreversible actions",
     "Require human approval before execution — e.g. protect your main branch so the agent can only open pull requests, never push directly."},
    {"Separate credentials for AI agents",
     nil}
  ]

  def run do
    logo_b64 = @logo |> File.read!() |> Base.encode64()

    tmp = Path.join(System.tmp_dir!(), "checklist_#{System.unique_integer([:positive])}.html")
    File.write!(tmp, html(logo_b64))

    chrome = find_chrome!()
    File.mkdir_p!(Path.dirname(@output))

    IO.puts("Generating PDF...")

    case System.cmd(
           chrome,
           [
             "--headless=new",
             "--disable-gpu",
             "--no-sandbox",
             "--no-pdf-header-footer",
             "--print-to-pdf=#{@output}",
             "file://#{tmp}"
           ],
           stderr_to_stdout: true
         ) do
      {_, 0} ->
        File.rm(tmp)
        IO.puts("PDF saved to: #{@output}")

      {out, code} ->
        File.rm(tmp)
        IO.puts("Chrome exited with code #{code}:\n#{out}")
        System.halt(1)
    end
  end

  defp find_chrome! do
    candidates = [
      "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
      "google-chrome",
      "google-chrome-stable",
      "chromium",
      "chromium-browser"
    ]

    Enum.find(candidates, fn path ->
      if String.starts_with?(path, "/"), do: File.exists?(path), else: System.find_executable(path)
    end) ||
      raise """
      Chrome not found. Install Google Chrome or Chromium, or put it on your PATH.
      Tried: #{Enum.join(candidates, ", ")}
      """
  end

  defp items_html do
    @items
    |> Enum.with_index()
    |> Enum.map_join("\n", fn {{title, note}, i} ->
      bg = if rem(i, 2) == 0, do: ~s(style="background:#f7f4f9;"), else: ""
      note_html = if note, do: ~s(<p class="note">#{note}</p>), else: ""

      """
      <label class="item" #{bg}>
        <input type="checkbox" name="item_#{i + 1}" />
        <div class="item-text">
          <p class="title">#{title}</p>
          #{note_html}
        </div>
      </label>
      """
    end)
  end

  defp html(logo_b64) do
    """
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8" />
      <title>Checklist: Hire Your First AI Agent Securely</title>
      <style>
        @page { size: A4; margin: 0; }

        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
          font-family: Helvetica, Arial, sans-serif;
          background: #fff;
          width: 210mm;
          min-height: 297mm;
          display: flex;
          flex-direction: column;
        }

        /* ── Header ── */
        header {
          background: #652c91;
          display: flex;
          align-items: center;
          justify-content: space-between;
          padding: 0 18mm;
          height: 22mm;
          flex-shrink: 0;
        }
        header img { height: 11mm; }
        header span { color: #fff; font-size: 8pt; }

        /* ── Title ── */
        .title-block {
          padding: 10mm 18mm 0;
        }
        .label {
          color: #b2a7b8;
          font-size: 8.5pt;
          letter-spacing: 1.5px;
          text-transform: uppercase;
          margin-bottom: 2.5mm;
        }
        h1 {
          color: #652c91;
          font-size: 22pt;
          font-weight: bold;
          line-height: 1.25;
          margin-bottom: 5mm;
        }
        .rule {
          border: none;
          border-top: 2pt solid #00927e;
          margin: 0 18mm 7mm;
        }

        /* ── Checklist ── */
        .checklist {
          padding: 0 15mm;
          flex: 1;
        }
        label.item {
          display: flex;
          align-items: flex-start;
          gap: 4mm;
          padding: 3mm 3mm;
          margin-bottom: 1.5mm;
          border-radius: 2px;
          cursor: pointer;
        }
        label.item input[type="checkbox"] {
          width: 4.5mm;
          height: 4.5mm;
          min-width: 4.5mm;
          margin-top: 1mm;
          accent-color: #652c91;
          cursor: pointer;
        }
        .title { font-size: 9.5pt; color: #4d4352; line-height: 1.4; }
        .note  { font-size: 8.5pt; color: #b2a7b8; font-style: italic; line-height: 1.3; margin-top: 0.5mm; }

        /* ── Closing ── */
        .closing {
          background: #005c4e;
          color: #fff;
          font-size: 9.5pt;
          font-style: italic;
          text-align: center;
          line-height: 1.5;
          padding: 5mm 10mm;
          margin: 5mm 15mm;
          border-radius: 3px;
        }
        .closing b { font-style: normal; }

        /* ── Need help ── */
        .need-help {
          text-align: center;
          padding: 4mm 18mm 18mm;
        }
        .need-help h2 { font-size: 18pt; color: #4d4352; margin-bottom: 3mm; }
        .need-help p  { font-size: 10pt; color: #4d4352; line-height: 1.7; }
        .need-help a  { color: #00927e; font-weight: bold; text-decoration: none; }

        /* ── Footer ── */
        footer {
          background: #4d4352;
          color: #b2a7b8;
          font-size: 8pt;
          text-align: center;
          height: 14mm;
          display: flex;
          align-items: center;
          justify-content: center;
          flex-shrink: 0;
        }
      </style>
    </head>
    <body>

      <header>
        <img src="data:image/png;base64,#{logo_b64}" alt="Timeless Relic" />
        <span>timelessrelic.com</span>
      </header>

      <div class="title-block">
        <p class="label">Checklist</p>
        <h1>Hire Your First AI Agent<br>Securely</h1>
      </div>
      <hr class="rule" />

      <div class="checklist">
        #{items_html()}
      </div>

      <div class="closing">
        <b>In Short:</b> Start by treating your AI agent as you would treat a junior engineer. Supervise it and scale from there.
      </div>

      <div class="need-help">
        <h2>Need help?</h2>
        <p>Book a call at <a href="https://cal.com/carneiro">cal.com/carneiro</a></p>
        <p>or send me an email to <a href="mailto:mail@miguelcarneiro.pt">mail@miguelcarneiro.pt</a></p>
      </div>

      <footer>Timeless Relic LLC</footer>

    </body>
    </html>
    """
  end
end

Checklist.run()
