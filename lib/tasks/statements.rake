namespace :statements do
  desc "Generate monthly statements for all accounts"
  task generate: :environment do
    puts "Starting daily statement generation..."

    Account.find_each do |account|
      print "Account #{account.id} (#{account.name}): "
      
      generator = StatementGenerator.new(account)
      statement = generator.call
      
      if statement
        puts "GENERATED (End Date: #{statement.end_date}, Balance: $#{statement.ending_balance_cents / 100.0})"
      else
        puts "SKIPPED (Not due)"
      end
    end

    puts "Done."
  end
end

