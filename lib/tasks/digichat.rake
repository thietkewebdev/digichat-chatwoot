namespace :digichat do
  desc 'Provision DigiChat Intelligence dashboard app for all accounts'
  task provision_dashboard_app: :environment do
    DigichatTracker::DashboardAppProvisioner.ensure_all!
    puts 'DigiChat dashboard app provisioning complete.'
  end
end
