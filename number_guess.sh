#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Prompt User to enter username VARCHAR(22)
echo -e "Enter your username:"
read USERNAME

# Variable to store guess count
GUESS_COUNT=0

# Get user ID
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
# If new user
if [[ -z $USER_ID ]]
then
  # Add to User Table
  ADD_USER_TO_TABLE=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # "Welcome, <username>! It looks like this is your first time here."
  echo -e "Welcome, $USERNAME! It looks like this is your first time here."
else
  # If returning user
  # Get user Info
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE user_id = $USER_ID")
  GET_BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE user_id = $USER_ID")
  # "Welcome back, <username>! You have played <games_played> games, and your best game took <best_game> guesses."
  echo -e "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $GET_BEST_GAME guesses."
fi

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")


# Randomly generate a number from 1 and 1000
SECRET_NUMBER=$((($RANDOM % 1000) + 1))
# "Guess the secret number between 1 and 1000:"
echo -e "Guess the secret number between 1 and 1000:"
# Get initial input
read USER_GUESS
#Increase Guess count
((GUESS_COUNT++))

while [ $SECRET_NUMBER != $USER_GUESS ]
do
if [[ $USER_GUESS =~ ^-?[0-9]+$ ]]
then
  # VALID INPUT
  if [[ $SECRET_NUMBER < $USER_GUESS ]]
  then
    # If too high
    # "It's lower than that, guess again:"
    echo "It's lower than that, guess again:"
    read USER_GUESS
  else
    # If too low
    # It's higher than that, guess again:
    echo "It's higher than that, guess again:"
    read USER_GUESS
  fi
else
  # Invalid Input
  echo "That is not an integer, guess again:"
  read USER_GUESS
fi
#Increase Guess count
((GUESS_COUNT++))
done

# Number has been guessed
# If no previous games
if [[ -z $GET_BEST_GAME ]]
then
  # update new best_game
  SET_GUESS_COUNT=$($PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE user_id = $USER_ID")
fi
# If guess count is lower than current game count
if [[ $GUESS_COUNT < $GET_BEST_GAME ]]
then
  # update new best_game
  SET_GUESS_COUNT=$($PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE user_id = $USER_ID")
fi

# Update games_played and output answer
SET_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE user_id = $USER_ID")
echo -e "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
