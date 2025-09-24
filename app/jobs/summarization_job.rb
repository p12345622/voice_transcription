class SummarizationJob < ApplicationJob
  queue_as :default
  
  def perform(transcription_id)
    transcription = Transcription.find(transcription_id)
    transcription.generate_summary!
    
    # Broadcast update to frontend via ActionCable
    ActionCable.server.broadcast(
      "transcription_#{transcription.id}",
      { summary: transcription.summary, status: transcription.status }
    )
  end
end