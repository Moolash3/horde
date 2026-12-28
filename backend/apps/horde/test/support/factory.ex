defmodule Horde.Factory do
  @moduledoc """
  Test Factories
  """

  use ExMachina.Ecto, repo: Horde.Repo

  defdelegate author_factory(attrs), to: Horde.AuthorFactory
  defdelegate book_edition_author_join_factory(attrs), to: Horde.AuthorFactory
  defdelegate book_series_author_join_factory(attrs), to: Horde.AuthorFactory
  defdelegate with_author_join(struct, attrs), to: Horde.AuthorFactory
  defdelegate with_author_join(struct), to: Horde.AuthorFactory

  defdelegate book_factory(attrs), to: Horde.BookFactory
  defdelegate with_book_edition(book, attrs), to: Horde.BookFactory
  defdelegate with_book_edition(book), to: Horde.BookFactory
  defdelegate with_book_genre(book, attrs), to: Horde.BookFactory
  defdelegate with_book_genre(book), to: Horde.BookFactory

  defdelegate book_edition_factory(attrs), to: Horde.BookEditionFactory

  defdelegate book_genre_factory(attrs), to: Horde.BookGenreFactory
  defdelegate book_genre_join_factory(attrs), to: Horde.BookGenreFactory

  defdelegate book_series_factory(attrs), to: Horde.BookSeriesFactory
  defdelegate with_book(book_series, attrs), to: Horde.BookSeriesFactory
  defdelegate with_book(book_series), to: Horde.BookSeriesFactory

  defdelegate user_factory(attrs), to: Horde.UserFactory
  defdelegate user_credential_factory(attrs), to: Horde.UserCredentialFactory
end
