Application.ensure_all_started(:mox)
Mox.defmock(External.Meilisearch.HTTPMock, for: External.Meilisearch.Adapter)
