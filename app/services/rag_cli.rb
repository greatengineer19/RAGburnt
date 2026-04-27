class RagCli
  attr_reader :gemini_service

  def initialize(custom_docs_path: nil)
    @gemini_service = GeminiService.new
    puts "In progress with embedding..."
    @ms = MeilisearchRetrieval.new(docs: process_embeddings(custom_docs_path))
  end

  def run
    puts "RAG on Ruby. Type a question, or 'exit'."

    loop do
      print "> "
      user_prompt = STDIN.gets&.strip
      break if user_prompt.nil? || user_prompt.downcase == "exit"
      next if user_prompt.empty?

      hits = safe { @ms.search(question: user_prompt) } || []
      if hits.empty?
        puts "No context found."
        next
      end

      response = safe { @gemini_service.answer(query: user_prompt, hits: hits) }
      puts "\n#{response}\n"

      puts "Sources:"
      hits.each_with_index do |h, i|
        id = h["id"] || h.dig("_formatted", "id") || "unknown"
        puts "  [doc:#{i + 1}] #{id}"
      end
      puts
    end
  end

  private

  def safe(max_retries: 3)
    tries = 0

    begin
      Timeout.timeout(30) { return yield }
    rescue => e
      tries += 1
      sleep(0.5 * tries)
      retry if tries < max_retries
      warn "Error: #{e.class} #{e.message}"
      nil
    end
  end

  def process_embeddings(custom_docs_path)
    file_path = custom_docs_path.presence || "gt_new_zealand.txt"
    content = File.read(file_path).strip
    chunks = content.split(/\n{2,}/).each_slice(2).map { |pair| pair.join(" ") }

    docs = chunks.map.with_index do |chunk, i|
      { id: i, text: chunk, metadata: { source: file_path } }
    end

    embeddings = docs.map { |d| d.merge(embedding: @gemini_service.embed(d[:text]) )}
    embeddings
  end
end
