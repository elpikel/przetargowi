defmodule Przetargowi.Repo.Migrations.RemoveContentFromTenderDocuments do
  use Ecto.Migration

  def up do
    drop_if_exists index(:tender_documents, [:downloaded_at])

    alter table(:tender_documents) do
      remove :content
      remove :downloaded_at
      remove :download_error
    end

    # The download worker re-scheduled itself; its module no longer exists.
    execute """
    DELETE FROM oban_jobs
    WHERE worker IN (
      'Przetargowi.Workers.DownloadTenderDocuments',
      'Przetargowi.Workers.CleanupOldDocuments'
    )
    AND state IN ('available', 'scheduled', 'retryable')
    """
  end

  def down do
    alter table(:tender_documents) do
      add :content, :binary
      add :downloaded_at, :utc_datetime
      add :download_error, :string
    end

    create index(:tender_documents, [:downloaded_at])
  end
end
