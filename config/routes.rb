Rottenpotatoes::Application.routes.draw do
  root to: redirect('/movies')

  get '/search', to: 'movies#search_tmdb', as: 'search'

  post '/add_movie', to: 'movies#add_movie', as: 'add_movie'

  resources :movies do
    collection do
      get 'search', to: 'movies#search_tmdb'
    end
  end
end
