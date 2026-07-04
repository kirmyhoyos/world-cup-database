#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# ESCRIBE TU CÓDIGO AQUÍ ABAJO:

# 1. Borrar datos existentes (opcional pero recomendado para empezar de cero)
echo "$($PSQL "TRUNCATE games, teams")"

# 2. Leer el archivo CSV línea por línea
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT W_GOALS O_GOALS
do
  # Saltar la primera línea (encabezados)
  if [[ $YEAR != "year" ]]
  then
    # Lógica para insertar equipos y juegos usando $PSQL
    # ... aquí va tu lógica de inserción ...
    # 1. Insertar los equipos (usamos ON CONFLICT para ignorar duplicados)
    $PSQL "INSERT INTO teams(name) VALUES('$WINNER') ON CONFLICT(name) DO NOTHING"
    $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT') ON CONFLICT(name) DO NOTHING"

    # 2. Obtener los IDs de los equipos
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")

    # 3. Insertar el juego
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $W_GOALS, $O_GOALS)"
  fi
done
