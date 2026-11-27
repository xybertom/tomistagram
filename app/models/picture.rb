class Picture < ApplicationRecord
    belongs_to :user
    has_one_attached :file
    has_one_attached :preview

    # 一覧表示用の軽量な画像。プレビューが無い場合は原寸にフォールバックする。
    def thumbnail
        preview.attached? ? preview : file
    end
end
