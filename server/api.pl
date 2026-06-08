:- module(api, [
    start_handler/1,
    answer_handler/1,
    reset_handler/1,
    explain_handler/1
]).

:- use_module(library(http/http_json)).
:- use_module(library(http/http_client)).

start_handler(Request) :-
    http_read_json_dict(Request, Dict),
    (   get_dict(category, Dict, CategoryAtom)
    ->  atom_string(Category, CategoryAtom)
    ;   memberchk(method(options), Request)
    ->  cors_reply(options)
    ),
    (   (Category = emulsion ; Category = unsure)
    ->  start_consultation(Category, Response),
        reply_json(Response)
    ;   reply_json(json([error=invalid_category, message='Category must be "emulsion" or "unsure"']), [status(400)])
    ),
    !.

answer_handler(Request) :-
    http_read_json_dict(Request, Dict),
    (   get_dict(question_id, Dict, QuestionIDAtom),
        get_dict(answer, Dict, AnswerAtom)
    ->  atom_string(QuestionID, QuestionIDAtom),
        atom_string(Answer, AnswerAtom)
    ;   reply_json(json([error=invalid_request, message='Requires question_id and answer']), [status(400)])
    ),
    process_answer(QuestionID, Answer, Response),
    reply_json(Response),
    !.

reset_handler(_Request) :-
    reset_consultation,
    reply_json(json([status=reset])).

explain_handler(Request) :-
    (   current_diagnosis(Diagnosis)
    ->  get_explanation(Diagnosis, Response),
        reply_json(Response)
    ;   reply_json(json([error=no_diagnosis, message='No diagnosis available yet']), [status(400)])
    ),
    !.