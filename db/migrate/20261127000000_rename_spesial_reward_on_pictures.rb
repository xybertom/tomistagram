class RenameSpesialRewardOnPictures < ActiveRecord::Migration[7.1]
  def up
    rename_column :pictures, :spesial_reward, :special_reward
    # 元のマイグレーションが :bool で作っており、SQLite では schema.rb に出力できなかったため :boolean に揃える
    change_column :pictures, :special_reward, :boolean, null: false, default: false
  end

  def down
    rename_column :pictures, :special_reward, :spesial_reward
  end
end
