class TranscriptionsController < ApplicationController
before_action :set_transcription, only: [:show, :summary]
  
  def index
    @transcriptions = Transcription.order(created_at: :desc).limit(10)
  end
  
  def new
    @transcription = Transcription.new
  end
  
  def create
    @transcription = Transcription.new(transcription_params)
    
    if @transcription.save
      render json: { 
        status: 'success', 
        id: @transcription.id,
        redirect_url: transcription_path(@transcription)
      }
    else
      render json: { 
        status: 'error', 
        errors: @transcription.errors.full_messages 
      }, status: 422
    end
  end
  
  def show
    @summary = @transcription.summary
  end
  
  def summary
    render json: { summary: @transcription.summary }
  end
  
  def stream_transcription
    # Handle streaming transcription chunks
    content = params[:content]
    session_id = params[:session_id]
    
    # Broadcast to the specific session
    ActionCable.server.broadcast(
      "transcription_#{session_id}",
      { content: content, timestamp: Time.current }
    )
    
    render json: { status: 'received' }
  end
  
  private
  
  def set_transcription
    @transcription = Transcription.find(params[:id])
  end
  
  def transcription_params
    params.require(:transcription).permit(:content, :speaker_labels)
  end
end
