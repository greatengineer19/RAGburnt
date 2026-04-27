class GeminiService
  EMBED_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-exp-03-07:embedContent"
  GEMINI_EMBED_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-001:embedContent"

  def initialize
    @llm = Langchain::LLM::GoogleGemini.new(
      api_key: ENV["GEMINI_API_KEY"],
      default_options: {
        temperature: 0.2,
        chat_model: GEMINI_MODEL_NAME,
        chat_completion_model_name: GEMINI_MODEL_NAME,
        embeddings_model_name: "gemini-embedding-001"  # was "embedding-001"
      }
    )
  end

  def record
    @llm
  end

  def answer(query:, hits:)
    context = build_context(hits, max_chars: 6_000)
    messages = [
      {
        role: "system", parts: [{ text: "You are a helpful assistant. Answer using only the provided context. Cite sources like [doc:index]. If the answer is not in the context, say you do not know."}],
        role: "user", parts: [{ text: "Query: #{query}\n\nContext:\n#{context}\n\nAnswer:"}]
      }
    ]

    @llm.chat(messages: messages).chat_completion
  end

  # Bypass langchainrb's broken embed — hits the API directly
  def embed(text)
    response = Faraday.post(
      "#{GEMINI_EMBED_URL}?key=#{ENV['GEMINI_API_KEY']}",
      { content: { parts: [{ text: text }] }, outputDimensionality: 768 }.to_json,
      "Content-Type" => "application/json"
    )

    body = JSON.parse(response.body)
    raise "Embed error: #{body}" unless response.status == 200

    body.dig("embedding", "values")
  end

  private

  def build_context(hits, max_chars:)
    buf = +""
    hits.each_with_index do |hit, i|
      # Use "text" — the field name stored when indexing documents.
      # Strip "embedding" (768 floats) — it's only for vector search, not for the LLM.
      snippet = hit["text"] || hit["content"] || hit["snippet"] || ""
      block = "[doc:#{i + 1}] #{snippet}\n"

      break if buf.size + block.size > max_chars

      buf << block
    end
    buf
  end
end
