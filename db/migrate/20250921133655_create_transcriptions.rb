class CreateTranscriptions < ActiveRecord::Migration[7.2]
  def change
    create_table :transcriptions do |t|
      t.text :content, null: false
      t.text :summary
      t.integer :status, default: 0
      t.string :session_id
      t.json :metadata, default: {}
      
      t.timestamps
    end
    add_index :transcriptions, :session_id
    add_index :transcriptions, :status
  end
end
