require 'debug'
require 'awesome_print'
require 'bcrypt'
require 'dotenv/load'

class App < Sinatra::Base
    register Sinatra::Reloader

    enable :sessions
    set :session_secret, ENV.fetch('SESSION_SECRET')

    helpers do
        def current_user
            return nil unless session[:user_id]
            @current_user ||= db.execute('SELECT * FROM users WHERE id = ?', session[:user_id]).first
        end

        def log_in(user_id)
            session.clear
            session[:user_id] = user_id
        end

        def db
            return @db if @db

            @db = SQLite3::Database.new(DB_PATH)
            @db.results_as_hash = true

            return @db
        end
    end

    before do
        public_paths = ['/login', '/register']
        redirect '/login' unless session[:user_id] || public_paths.include?(request.path_info)
    end

    get '/register' do
        erb(:'users/register')
    end

    post '/register' do
        username = params[:username].to_s.strip

        if params[:password] != params[:password_confirm]
            @error = 'Passwords do not match.'
            halt 400, erb(:'users/register')
        end

        if username.empty? || params[:password].to_s.length < 8
            @error = 'Please fill all the fields, password must be at least 8 characters.'
            halt 400, erb(:'users/register')
        end

        hash = BCrypt::Password.create(params[:password])

        begin
            db.execute('INSERT INTO users (username, password) VALUES (?, ?)', [username, hash])
        rescue SQLite3::ConstraintException
            @error = 'Username already registered'
            halt 409, erb(:'users/register')
        end

        log_in(db.last_insert_row_id)
        redirect '/'
    end

    get '/login' do
        erb(:'users/login')
    end

    post '/login' do
        user = db.execute('SELECT * FROM users WHERE username = ?', params[:username].to_s.strip).first

        if user && BCrypt::Password.new(user['password']) == params[:password]
            log_in(user['id'])
            redirect '/'
        else
            @error = 'Wrong username or password.'
            halt 401, erb(:'users/login')
        end
    end

    get '/logout' do
        session.clear
        redirect '/'
    end

    get '/' do
        erb(:'todos/index')
    end

end
