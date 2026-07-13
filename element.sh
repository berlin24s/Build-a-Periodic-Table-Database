#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z "$1" ]]
then
  echo "Please provide an element as an argument."
else
  SEARCH_TERM=$(printf "%s" "$1" | sed "s/'/''/g")

  ELEMENT_RESULT=$($PSQL "
    SELECT
      e.atomic_number,
      e.name,
      e.symbol,
      t.type,
      p.atomic_mass,
      p.melting_point_celsius,
      p.boiling_point_celsius
    FROM elements AS e
    JOIN properties AS p
      USING(atomic_number)
    JOIN types AS t
      USING(type_id)
    WHERE e.atomic_number::VARCHAR = '$SEARCH_TERM'
       OR e.symbol = '$SEARCH_TERM'
       OR e.name = '$SEARCH_TERM'
    LIMIT 1;
  ")

  if [[ -z "$ELEMENT_RESULT" ]]
  then
    echo "I could not find that element in the database."
  else
    IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT <<< "$ELEMENT_RESULT"

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi
fi

