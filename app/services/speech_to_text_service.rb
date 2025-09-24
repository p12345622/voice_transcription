class SpeechToTextService
  include HTTParty
  
  # Using OpenAI Whisper API - you can switch to Deepgram, AssemblyAI, etc.
  base_uri 'https://api.openai.com/v1'
  
  def initialize(audio_file)
    @audio_file = audio_file
    @api_key = Rails.application.credentials.openai_api_key
  end
  
  def transcribe
    options = {
      headers: {
        'Authorization' => "Bearer #{@api_key}"
      },
      body: {
        file: @audio_file,
        model: 'whisper-1',
        response_format: 'json',
        language: 'en'
      }
    }
    
    response = self.class.post('/audio/transcriptions', options)
    
    if response.success?
      response.parsed_response['text']
    else
      raise "Transcription failed: #{response.body}"
    end
  end
end
