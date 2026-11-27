require 'sqlite3'
require_relative '../config'

db = SQLite3::Database.new(DB_PATH)

puts "Using database: #{DB_PATH}"
puts "🧹 Removing old tables..."
db.execute('DROP TABLE IF EXISTS tasks')
db.execute('DROP TABLE IF EXISTS lists')
db.execute('DROP TABLE IF EXISTS users')

puts "🧱 Creating new tables..."
db.execute('CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT,
            completion INTEGER DEFAULT 0,
            creation TEXT NOT NULL,
            modification TEXT,
            due TEXT )')

db.execute('CREATE TABLE lists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            creation TEXT NOT NULL,
            modified TEXT)')

db.execute('CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL)')

db.execute('CREATE TABLE list_task_relations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            list_id INTEGER NOT NULL,
            task_id INTEGER NOT NULL)')

db.execute('CREATE TABLE user_list_relations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            list_id INTEGER NOT NULL)')

puts "🍎 Fyller på med data..."

puts "✅ Databasen är seedad!"