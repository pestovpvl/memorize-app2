Rails.application.routes.draw do
  authenticated :user do
    root 'cards#learn', as: :authenticated_root
  end

  unauthenticated do
    root 'pages#about', as: :unauthenticated_root
  end
  get "/up", to: "health#show"
  get "/native/path_configuration/android_v1.json", to: "native#android_path_configuration"

  resources :leitner_card_boxes
  resources :cards do
    collection do
      get :learn
      get :learned_cards
      post :import
    end
    member do
      post :remember
      post :forget
    end
  end

  resource :setting, only: %i[edit update]
  resource :mobile_export, only: :show

  devise_for :users
  get 'memory_systems', to: 'memory_systems#index'
  get '/api/gpt_sentence/:message', to: 'api#gpt_sentence'
  get '/api/gpt_card_explanation/:word', to: 'api#gpt_card_explanation'
  get '/api/gpt_card_translate/:word', to: 'api#gpt_card_translate'
  get '/api/gpt_phonetic_transcription/:word', to: 'api#gpt_phonetic_transcription'
  post "/api/gpt_read_text", to: "api#gpt_read_text"
  get 'statistics', to: 'statistics#index'
  
  # SEO pages
  get 'about', to: 'pages#about'
  get 'features', to: 'pages#features'
  get 'how-it-works', to: 'pages#how_it_works'
  get 'benefits', to: 'pages#benefits'
end
