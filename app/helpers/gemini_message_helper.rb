module GeminiMessageHelper
  def self.format_messages(message)
    message = message.presence || "why is the sky blue?"
    [
      { role: "user", parts: [{ text: message }]}
    ]
  end
end
