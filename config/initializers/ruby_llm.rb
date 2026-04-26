RubyLLM.configure do |config|
  config.default_model = GEMINI_MODEL_NAME
  config.default_image_model = GEMINI_IMAGE_MODEL_NAME
  config.default_moderation_model = GEMINI_MODEL_NAME
  config.gemini_api_key = ENV['GEMINI_API_KEY']
end
