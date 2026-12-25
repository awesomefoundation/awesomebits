class AddChapterAndCreatedAtIndexToProjects < ActiveRecord::Migration[7.2]
  disable_ddl_transaction!

  def change
    add_index :projects, [:chapter_id, :created_at],
      include: [:id], algorithm: :concurrently
  end
end
