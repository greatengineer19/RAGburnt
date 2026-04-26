OpenAI.configure do |config|
  config.access_token = ENV.fetch("OPENAI_API_KEY")
end

GPT_MODEL = "gpt-5.4-nano-2026-03-17"
