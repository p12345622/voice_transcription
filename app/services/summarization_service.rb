class SummarizationService
  include HTTParty
  
  def initialize(text)
    @text = text
    @api_key = Rails.application.credentials.openai_api_key
  end
  
  def call
    return "Text too short for summarization." if @text.length < 100
    
    prompt = build_prompt
    
    options = {
      headers: {
        'Content-Type' => 'application/json',
        'Authorization' => "Bearer #{@api_key}"
      },
      body: {
        model: 'gpt-3.5-turbo',
        messages: [
          {
            role: 'system',
            content: 'You are a helpful assistant that creates concise summaries of conversations and speeches.'
          },
          {
            role: 'user',
            content: prompt
          }
        ],
        max_tokens: 150,
        temperature: 0.3
      }.to_json
    }
    
    response = HTTParty.post(
      'https://api.openai.com/v1/chat/completions',
      options
    )
    
    if response.success?
      response.parsed_response.dig('choices', 0, 'message', 'content')&.strip
    else
      "Unable to generate summary at this time."
    end
  end
  
  private
  
  def build_prompt
    <<~PROMPT
      Please provide a concise summary of the following transcribed conversation or speech. 
      Focus on the main points, key topics discussed, and any important conclusions or decisions made.
      
      Transcription:
      #{@text}
      
      Summary:
    PROMPT
  end
end
