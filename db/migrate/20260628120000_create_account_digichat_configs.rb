class CreateAccountDigichatConfigs < ActiveRecord::Migration[7.1]
  def change
    create_table :account_digichat_configs do |t|
      t.references :account, null: false, index: { unique: true }
      t.string :tracker_site_id, null: false
      t.string :public_widget_key
      t.bigint :chatwoot_inbox_id
      t.string :chatwoot_website_token
      t.datetime :provisioned_at

      t.timestamps
    end

    add_index :account_digichat_configs, :tracker_site_id, unique: true
    add_index :account_digichat_configs, :public_widget_key, unique: true, where: 'public_widget_key IS NOT NULL'
  end
end
