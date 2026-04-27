file_path = "gt_new_zealand.txt"
content = File.read(file_path).strip
chunks = content.split(/\n{2,}/).each_slice(2).map { |pair| pair.join(" ") }

docs = chunks.map.with_index do |chunk, i|
  { id: i, text: chunk, metadata: { source: file_path } }
end

svc = GeminiService.new
embeddings = docs.map { |d| d.merge(embedding: svc.embed(d[:text]) )}

class MeilisearchRetrieval
  attr_reader :docs, :limit

  def initialize(docs:, limit: 1000)
    @docs = docs
    @limit = limit
  end

  def retrieve(question: "How many days do we need to travel in New Zealand?")
    client = Meilisearch::Client.new("http://127.0.0.1:7700", ENV["MEILISEARCH_MASTER_KEY"])
    index = client.send(:index_object, 'documents', 'id')
    index.add_documents(docs)

    index.search(question)["hits"][0..limit]
  end
end

question = "How many days do we need to travel in New Zealand?"
hits = MeilisearchRetrieval.new(docs: embeddings, question: question).call

# Strip embeddings before passing to LLM — vectors are for search only, not context
clean_hits = hits.map { |h| h.except("embedding") }
ans_of_gemini = svc.answer(query: question, hits: clean_hits)
puts ans_of_gemini
