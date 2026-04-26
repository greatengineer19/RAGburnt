class EnablePgVector < ActiveRecord::Migration[8.0]
  def change
    enable_extension "vector"
  end
end

class AddEmbeddingToItems < ActiveRecord::Migration[8.0]
  def change
    add_columns :items, :embedding, :vector, limit: 128
  end
end

client = OpenAI::Client.new(access_token: OPENAI_API_KEY)
item = Item.new
item.embedding = get_embedding(
  client, "A dog eating a shoe"
)

gem "neighbour" # https://github.com/ankane/neighbor

class Item < ApplicationRecord
  has_neighbors :embedding
end

item.nearest_neighbors(:embedding, distance: "cosine").first(5)

# langchainrb
# this abstraction allows you to easily switch between different LLM backends without changing your app code.

gem "langchainrb"

llm = Langchain::LLM::OpenAI.new(api_key: OPENAI_API_KEY)

response = llm.embed(
  text: "A red and green painting in a square frame",
  model: "text-embedding-3-large"
)

messages = [
  {
    role: "system", content: "You are a helpful assistant."
  },
  {
    role: "user", content: "What's the weather like today?"
  }
]
response = llm.chat(messages: messages)
chat_completion = response.chat_completion

# simple rag app with langchain
llm = Langchain::LLM::OpenAI.new(
  api_key: ENV["OPENAI_API_KEY"],
  default_options: {
    chat_completion_model_name: "gpt-4o",
    embeddings_model_name: "text-embedding-3-large"
  }
)

database = Langchain::Vectorsearch::Pgvector.new(
  index_name: "company_secrets",
  llm: llm,
  url: "postgres://user:password@localhost:5432/database_name"
)

database.add_data(
  paths: [
    "/path-to-projects/rag/storage/knowledge.pdf",
    "/path-to-projects/rag/storage/secrets.txt"
  ]
)

results = database.ask(question: "Who's in charge?", k: 3)
answer = "Answer: #{results.chat_completion}"


rag, meng improve query dari user ke AI, dari AI ke RAG supaya bisa match dan mendapatkan info yang lebih akurat
dari database yang size-nya besar.

e.g user -> prompt -> AI -> answer -> user
dengan RAG

user -> prompt -> AI
documents -> embedding -> vector db -> AI

user -> embedding model -> EM search at vector DB -> Vector DB chat to Chatbot -> get response
