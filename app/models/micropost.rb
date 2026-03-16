class Micropost < ApplicationRecord
  belongs_to :user
  # content（コンテンツ：内容）の長さが最大140文字であることを検証します。
  validates :content, length: { maximum: 140 }
end
