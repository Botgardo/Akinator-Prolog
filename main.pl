:- encoding(utf8).
:- set_prolog_flag(encoding, utf8).
:- use_module(library(readutil)).

:- dynamic nodo/4.
:- dynamic personaje/2.

ruta_base(Ruta) :-
    source_file(ruta_base(_), Main),
    file_directory_name(Main, Dir),
    atomic_list_concat([Dir, '/base.pl'], Ruta).

nodo(1, '¿Es un personaje de ficción?', 2, 3).
nodo(2, '¿Es un superhéroe?',           4, 5).
nodo(3, '¿Es un científico?',           6, 7).

personaje(4, 'Spider-Man').
personaje(5, 'Hermione Granger').
personaje(6, 'Albert Einstein').
personaje(7, 'Napoleón Bonaparte').

leer_respuesta(Resp) :-
    read_line_to_string(user_input, Raw),
    string_lower(Raw, Lower),
    normalizar(Lower, Resp), !.
leer_respuesta(Resp) :-
    writeln('Por favor responde "si" o "no".'),
    leer_respuesta(Resp).

normalizar("si",  si).
normalizar("sí",  si).
normalizar("s",   si).
normalizar("yes", si).
normalizar("no",  no).
normalizar("n",   no).

jugar(Id) :-
    personaje(Id, Nombre), !,
    adivinar(Id, Nombre).

jugar(Id) :-
    nodo(Id, Pregunta, HijoSi, HijoNo),
    format("~w~n> ", [Pregunta]),
    flush_output,
    leer_respuesta(Resp),
    (   Resp = si
    ->  jugar(HijoSi)
    ;   jugar(HijoNo)
    ).

adivinar(IdHoja, Nombre) :-
    format("~n¡Creo que es: ~w!~n", [Nombre]),
    writeln('¿Estoy en lo correcto? (si/no): '),
    flush_output,
    leer_respuesta(Resp),
    (   Resp = si
    ->  writeln('¡Excelente, gané!')
    ;   aprender(IdHoja, Nombre)
    ).

aprender(IdHoja, NombreViejo) :-
    writeln('¿Quién era el personaje? '),
    read_line_to_string(user_input, NombreNuevo),
    format('¿Qué pregunta distingue a ~w de ~w?~n', [NombreNuevo, NombreViejo]),
    read_line_to_string(user_input, PreguntaNueva),
    expandir_arbol(IdHoja, NombreNuevo, PreguntaNueva).

expandir_arbol(IdHoja, NombreNuevo, Pregunta) :-
    siguiente_id(IdSi),
    IdNo is IdSi + 1,
    personaje(IdHoja, NombreViejo),
    retract(personaje(IdHoja, NombreViejo)),
    assertz(personaje(IdSi, NombreNuevo)),
    assertz(personaje(IdNo, NombreViejo)),
    assertz(nodo(IdHoja, Pregunta, IdSi, IdNo)),
    guardar_base,
    writeln('¡Aprendido! Lo recordaré para la próxima.').

siguiente_id(Id) :-
    findall(N, (
        (nodo(N, _, _, _) ; personaje(N, _)),
        integer(N)
    ), Ids),
    (   Ids = []
    ->  Id is 8        % primer ID libre después del árbol inicial
    ;   max_list(Ids, Max),
        Id is Max + 1
    ).

guardar_base :-
    ruta_base(Ruta),
    open(Ruta, write, Stream),
    forall(
        nodo(Id, Pregunta, HijoSi, HijoNo),
        format(Stream, "nodo(~q, ~q, ~q, ~q).~n", [Id, Pregunta, HijoSi, HijoNo])
    ),
    forall(
        personaje(Id, Nombre),
        format(Stream, "personaje(~q, ~q).~n", [Id, Nombre])
    ),
    close(Stream).

cargar_base :-
    ruta_base(Ruta),
    (   exists_file(Ruta)
    ->  retractall(nodo(_, _, _, _)),
        retractall(personaje(_, _)),
        consult(Ruta),
        writeln('Base de conocimiento cargada.')
    ;   writeln('Usando árbol inicial.')
    ).

inicio :-
    writeln("=== Akinator Prolog ==="),
    cargar_base,
    jugar(1),
    writeln('¿Quieres intentarlo de nuevo? (si/no): '),
    flush_output,
    leer_respuesta(R),
    (R = si -> inicio ; writeln('¡Hasta luego!')).

:- initialization(inicio, main).