class SetDefaultSourceUrlOnAppSettings < ActiveRecord::Migration[8.1]
  CATEDRA_URL = "https://ecorrons.github.io/cryptics-api/v1/cryptics.json"

  def change
    up_only { execute "UPDATE app_settings SET source_url = '#{CATEDRA_URL}' WHERE source_url IS NULL OR trim(source_url) = ''" }
    change_column_default :app_settings, :source_url, from: nil, to: CATEDRA_URL
    change_column_null :app_settings, :source_url, false
  end
end
