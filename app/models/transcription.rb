class Transcription < ApplicationRecord
	validates :content, presence: true
  
  def summary
	  return @summary if @summary
	  @summary = generate_summary_with_openai
	end

  private
  
  def generate_summary_with_openai
    return "Summary service unavailable" unless Rails.application.credentials.openai_api_key
    
    response = HTTParty.post(
      'https://api.openai.com/v1/chat/completions',
      headers: {
        'Authorization' => "Bearer #{Rails.application.credentials.openai_api_key}",
        'Content-Type' => 'application/json'
      },
      body: {
        model: 'gpt-3.5-turbo',
        messages: [
          {
            role: 'system',
            content: 'You are a helpful assistant that creates concise summaries of conversations or text.'
          },
          {
            role: 'user',
            content: "Please summarize the following transcription in 2-3 sentences:\n\n#{content}"
          }
        ],
        max_tokens: 150
      }.to_json
    )
    
    if response.success?
      response.dig('choices', 0, 'message', 'content')&.strip
    else
      "Error generating summary: #{response['error']['message']}"
    end
  rescue => e
    "Error generating summary: #{e.message}"
  end
end
