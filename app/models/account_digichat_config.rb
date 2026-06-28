# == Schema Information
#
# Table name: account_digichat_configs
#
#  id                     :bigint           not null, primary key
#  account_id             :bigint           not null
#  chatwoot_inbox_id      :bigint
#  chatwoot_website_token :string
#  provisioned_at         :datetime
#  public_widget_key      :string
#  tracker_site_id        :string           not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
class AccountDigichatConfig < ApplicationRecord
  belongs_to :account

  validates :account_id, presence: true, uniqueness: true
  validates :tracker_site_id, presence: true, uniqueness: true
end
