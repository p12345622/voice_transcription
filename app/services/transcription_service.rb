 def initialize(api_key = nil)
    @api_key = api_key || Rails.application.credentials.deepgram_api_key
  end
  
  def transcribe_audio(audio_data, options = {})
    # Using Deepgram API for transcription
    response = HTTParty.post(
      'https://api.deepgram.com/v1/listen',
      headers: {
        'Authorization' => "Token #{@api_key}",
        'Content-Type' => 'audio/wav'
      },
      body: audio_data,
      query: {
        punctuate: true,
        diarize: options[:diarize] || false,
        language: options[:language] || 'en-US'
      }
    )
    
    if response.success?
      parse_deepgram_response(response)
    else
      { error: "Transcription failed: #{response['message']}" }
    end
  rescue => e
    { error: "Transcription error: #{e.message}" }
  end
  
  private
  
  def parse_deepgram_response(response)
    transcript = response.dig('results', 'channels', 0, 'alternatives', 0, 'transcript')
    words = response.dig('results', 'channels', 0, 'alternatives', 0, 'words') || []
    
    {
      transcript: transcript,
      words: words,
      confidence: response.dig('results', 'channels', 0, 'alternatives', 0, 'confidence')
    }
  end