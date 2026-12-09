# Library Management – SQL Project (MySQL)

A small project covering table design, relationships, joins, aggregation, views and transactions.

## Tables
- **authors** – book authors
- **books** – titles, genre, stock (linked to authors)
- **members** – library members
- **loans** – which member borrowed which book, due and return dates

## Relationships
authors 1 → N books · books 1 → N loans · members 1 → N loans

## How to run
    mysql -u root -p < library_project.sql

Or open `library_project.sql` in MySQL Workbench and run the whole script.

The script has three sections: schema, sample data, and queries.
Note: it starts with `DROP DATABASE IF EXISTS library_db;`, so re-running resets the data.

## Concepts covered
PRIMARY/FOREIGN KEY, UNIQUE, CHECK, INDEX, INNER/LEFT JOIN, GROUP BY, aggregates,
date functions, VIEW, TRANSACTION.

## Ideas to extend
Add a fines table, a categories table, or a stored procedure for borrowing books.
