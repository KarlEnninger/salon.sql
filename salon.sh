#!/bin/bash

# Configure database connection
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

MAIN_MENU() {
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to my Salon, how may I help you?\n"
SERVICES=$($PSQL "SELECT service_id, name FROM services")
echo "$SERVICES" | sed "s/|/ /g" | while read SERVICE_ID NAME
do
  echo -e "$SERVICE_ID) $NAME"
done

read SERVICE_ID_SELECTED
 
if [[ ! $SERVICE_ID_SELECTED =~ [0-3] ]]
then
  MAIN_MENU "That is not a valid option!"
else
  echo -e "What is your phone number?\n"
  read CUSTOMER_PHONE

  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "I don't have a record for that phone number, what is your name?\n"
    read CUSTOMER_NAME

    INSERT_NEW_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  echo -e "At what time would you like your appointment, $CUSTOMER_NAME?"
  read SERVICE_TIME

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo -e "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

fi

}

MAIN_MENU