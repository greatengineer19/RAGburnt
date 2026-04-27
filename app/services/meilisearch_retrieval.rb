class MeilisearchRetrieval
  attr_reader :docs, :limit, :index

  def initialize(docs:, limit: 1000)
    @docs = docs
    @limit = limit

    client = Meilisearch::Client.new(ENV["MEILISEARCH_IP_ADDRESS"], ENV["MEILISEARCH_MASTER_KEY"])
    @index = client.send(:index_object, 'documents', 'id')
    @index.add_documents(@docs)
  end

  def search(question: "How many days do we need to travel in New Zealand?")
    hits_result = index.search(question)["hits"]
    puts "Found #{hits_result.size} hits result"
    puts "\n"
    puts hits_result
    hits_result[0..limit]
  end
end
