% See also RDF.

% Append-only database.

% Source: https://www.youtube.com/watch?v=oo-7mN9WXTw
% https://gist.github.com/pithyless/e00362aa6061bfb4e4749079a33be073

% Sets.
% Find all names.
% ?- findall(Name, db(_, user/name, Name), Names).
% Find all id and names.
% ?- findall(ID-Name, db(ID, user/name, Name), Es).

% Join.
% ?- db(E, user/name, "richhickey"), db(E, user/email, Email).

% Reference - Ident.
% Find repository knowing the username.
% ?-
%     db(E0, user/name, "tonsky"),
%     db(E1, repo/owner, E0),
%     db(E1, repo/slug, Repo).

% Circular References.
% Find repositories that are fork.
% ?- db(E, repo/slug, Repo), db(E, repo/fork, _).
% Find repositories that have fork.
% ?- db(E0, repo/slug, Orig), db(E1, repo/slug, Fork), db(E1, repo/fork, E0).

% Multiple values.
% Find languages.
% ?- db(_, repo/lang, Lang).
% Find repository-languages.
% ?- db(E, repo/slug, Repo), db(E, repo/lang, Lang).

% Multiple references.
% ?-
%     db(E0, repo/slug, Repo),
%     findall(E, db(E, user/stars, E0), Es),
%     list_length(Es, Count).

% Predicates.
% Find repository that starts with 'c'.
% ?- db(_, repo/slug, Repo), Repo = ['c'|_].

% db(Entity, Attribute, Value)
db(11, user/name, "richhickey").
db(22, user/name, "tonsky").
db(33, user/name, "pithyless").

db(11, user/email, "rich@e.com").
db(22, user/email, "nikita@e.com").
db(33, user/email, "norbert@e.com").

db(44, org/name, "clojure").
db(55, repo/slug, "clojure/clojure").
db(55, repo/owner, 44).
db(66, repo/slug, "tonsky/datascript").
db(66, repo/owner, 22).

db(77, repo/slug, "pithyless/datascript").
db(77, repo/owner, 33).
db(77, repo/fork, 66).

db(55, repo/lang, "clojure").
db(55, repo/lang, "java").
db(66, repo/lang, "clojure").
db(66, repo/lang, "javascript").
db(77, repo/lang, "clojure").
db(77, repo/lang, "javascript").

db(11, user/stars, 55).
db(22, user/stars, 55).
db(22, user/stars, 66).
db(33, user/stars, 55).
db(33, user/stars, 66).

% Databases as indices.
% Switch the other of the three columns allows ones to emulate any
% database.
%       Structure       Index
%       key/value       A.V.E
%       row             E.A.V
%       column          A.E.V
%       document        E.A.V
%       graph           V.A.E
%       search          invertex-index

% Reified Attributes.
% A first-class entity can have attributes too.
% db(2, db/ident, user/name).
% db(2, db/valueType, db-type/string). % Verify during transaction.
% db(2, db/doc, "GitHub username").
% db(2, db/unique, db-unique/identity). % Verify during transaction.
% db(2, db/fulltext, true).
% db(11, 2, "richhickey").

% Transactions.
% How to update in an append-only database?
% EAV is enough to model the domain. The domain is information at rest.
% EAV is good for static system.
%
% To update the database is:
% db(Entity, Attribute, Value, Transaction, Operation).
% db(E, A, V, Tx, Op).
%
% db(11, user/name, "richhickey", 1000, true).
% db(22, user/name, "tonsky", 1000, true).
% db(33, user/name, "pithyless", 2000, true).
% db(99, user/name, "akway", 3000, true). % Asserting.
% db(22, user/name, "tonsky", 3000, false). % Retracting.
% db(22, user/name, "nikita", 3000, true). % Asserting. Update done.
%
% A transaction is atomic (same number = same time).
% Operation informs if the information must be retained or forgotten.
%
% db(33, user/name, "pithyless", 2000, true).
% db(2000, db/txInstant, 2018-04- ..., 2000, true).
% db(2000, tx/author, "Norbert", 2000, true).
% db(2000, tx/source, "GitHub import", 2000, true).

% Time Traveling.
% As of db 3000
% As of db #inst "2018-04-17"
% Since db #inst "2010-04-17"
% History db % Audit, tell everything about the system.
% Filter db #(without access to) % Management of permissions.
% with db transactions ... % If these transaction were true, what would be the result? No commitment (like a rollback).

% Pull API.
% Good to read online.
