def subscribed
    stream_from "transcription_#{params[:session_id]}"
  end
  
  def unsubscribed
  	stream_from "unsubscribed_#{params[:session_id]}"
  end
  
  def receive(data)
    if data['audio_chunk']
      ActionCable.server.broadcast(
        "transcription_#{params[:session_id]}",
        { content: data['transcription'], partial: true }
      )
    end
  end