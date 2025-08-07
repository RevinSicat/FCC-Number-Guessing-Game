#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME;

NUMBER_GUESS() {
  NUMBER_TO_GUESS=$((RANDOM % 1000 + 1))
  GUESS_COUNT=0
  echo "Guess the secret number between 1 and 1000:"
  while true
  do
    ((GUESS_COUNT++))
    read GUESS
    #check if input is a number
    if ! [[ "$GUESS" =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
    elif (( $NUMBER_TO_GUESS == $GUESS ))
    then
      echo "You guessed it in $GUESS_COUNT tries. The secret number was $NUMBER_TO_GUESS. Nice job!"
      break
    elif (( $NUMBER_TO_GUESS > $GUESS ))
    then
      echo "It's higher than that, guess again:"
    elif (( $NUMBER_TO_GUESS < $GUESS ))
    then
      echo "It's lower than that, guess again:"
    fi
  done
  SAVE_GAME_RESULTS $1 $GUESS_COUNT
}

SAVE_GAME_RESULTS(){ #$USERNAME $GUESS_COUNT
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username = '$1'" | tr -d '[:space:]')
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$1'" | tr -d '[:space:]')

  if [[ -z $GAMES_PLAYED ]]
  then
    UPDATE_USER=$($PSQL "UPDATE users SET games_played = 1, best_game = $2 WHERE username = '$1'")
  else
    ((GAMES_PLAYED++))
    if (( $2 < $BEST_GAME ))
    then
      UPDATE_USER=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED, best_game = $2 WHERE username = '$1'")
    else
      UPDATE_USER=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE username = '$1'")
    fi
  fi
}

PRINT_WELCOME() { #USERNAME
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username = '$1'" | tr -d '[:space:]')
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$1'" | tr -d '[:space:]')
  echo "Welcome back, $1! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
}

USERNAME_RESULT=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME'")
#if user doesn't exist
if [[ -z $USERNAME_RESULT ]]
then
  #insert new user to database
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
fi
USERNAME_RESULT=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME'")
PRINT_WELCOME $USERNAME_RESULT
NUMBER_GUESS $USERNAME_RESULT
