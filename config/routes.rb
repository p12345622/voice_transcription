Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  root 'transcriptions#index'
  
  get '/transcribe', to: 'transcriptions#new'
  post '/transcriptions', to: 'transcriptions#create'
  get '/transcriptions/:id', to: 'transcriptions#show'
  get '/summary/:id', to: 'transcriptions#summary'
  post '/stream_transcription', to: 'transcriptions#stream_transcription'
  
  mount ActionCable.server => '/cable'
end
