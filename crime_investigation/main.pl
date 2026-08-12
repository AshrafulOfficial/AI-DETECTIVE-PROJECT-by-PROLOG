% ======================================================================
% main.pl
% Entry point. Loads every module of the AI Detective system.
%
% To run interactively:
%     swipl main.pl
%     ?- start.
%
% To run a quick demo without the menu:
%     swipl main.pl
%     ?- full_report(museum_theft).
% ======================================================================

:- use_module(knowledge_base).
:- use_module(rules).
:- use_module(scoring).
:- use_module(explain).
:- use_module(recommend).
:- use_module(reconstruct).
:- use_module(menu).

:- initialization(banner).

banner :-
    format('~nAI Detective system loaded. Type: start.  to open the menu.~n').
