namespace :digichat do
  desc 'Provision DigiChat Intelligence dashboard app for all accounts'
  task provision_dashboard_app: :environment do
    DigichatTracker::DashboardAppProvisioner.ensure_all!
    puts 'DigiChat dashboard app provisioning complete.'
  end

  desc 'Provision DigiChat tracker site + widget inbox for an account (account_id)'
  task :provision_account, [:account_id] => :environment do |_task, args|
    account = Account.find(args[:account_id])
    result = DigichatTracker::AccountProvisioner.provision!(account)
    puts "Provisioned account #{account.id}: tracker_site_id=#{result.config.tracker_site_id}"
    puts "Embed snippet:\n#{result.embed_snippet}" if result.embed_snippet.present?
  end
end
