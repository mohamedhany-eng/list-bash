#!/bin/bash

TASK_FILE="tasks.csv"

if [ ! -f "$TASK_FILE" ]; then
    echo "ID,Title,Status,Date" > "$TASK_FILE"
fi

generate_id() {
    if [ $(wc -l < "$TASK_FILE") -eq 1 ]; then
        echo 1
    else
        tail -n 1 "$TASK_FILE" | cut -d',' -f1
    fi
}

add_task() {
    echo "Enter Task Title:"
    read title

    if [ -z "$title" ]; then
        echo "Error: Title cannot be empty!"
        return
    fi

    echo "Enter Due Date (optional):"
    read date

    last_id=$(tail -n 1 "$TASK_FILE" | cut -d',' -f1)

    if [[ "$last_id" =~ ^[0-9]+$ ]]; then
        new_id=$((last_id + 1))
    else
        new_id=1
    fi

    echo "$new_id,$title,Pending,$date" >> "$TASK_FILE"
    echo "Task added successfully!"
}

view_tasks() {
    echo "=============================="
    echo "         TASK LIST"
    echo "=============================="

    while IFS=',' read -r id title status date
    do
        if [ "$id" != "ID" ]; then
            echo "ID: $id"
            echo "Title: $title"
            echo "Status: $status"
            echo "Date: $date"
            echo "--------------------------"
        fi
    done < "$TASK_FILE"
}

edit_task() {
    echo "Enter Task ID to edit:"
    read task_id

    if grep -q "^$task_id," "$TASK_FILE"; then
        echo "Enter New Title:"
        read new_title

        echo "Enter New Date:"
        read new_date

        awk -F',' -v id="$task_id" -v title="$new_title" -v date="$new_date" '
        BEGIN {OFS=","}
        {
            if ($1 == id) {
                $2 = title
                $4 = date
            }
            print
        }' "$TASK_FILE" > temp.csv

        mv temp.csv "$TASK_FILE"
        echo "Task updated successfully!"
    else
        echo "Error: Task ID not found!"
    fi
}

delete_task() {
    echo "Enter Task ID to delete:"
    read task_id

    if grep -q "^$task_id," "$TASK_FILE"; then
        grep -v "^$task_id," "$TASK_FILE" > temp.csv
        mv temp.csv "$TASK_FILE"
        echo "Task deleted successfully!"
    else
        echo "Error: Task ID not found!"
    fi
}

complete_task() {
    echo "Enter Task ID to mark as completed:"
    read task_id

    if grep -q "^$task_id," "$TASK_FILE"; then
        awk -F',' -v id="$task_id" '
        BEGIN {OFS=","}
        {
            if ($1 == id)
                $3 = "Completed"
            print
        }' "$TASK_FILE" > temp.csv

        mv temp.csv "$TASK_FILE"
        echo "Task marked as completed!"
    else
        echo "Error: Task ID not found!"
    fi
}

load_tasks_array() {
    declare -a tasks
    index=0

    while IFS= read -r line
    do
        tasks[$index]="$line"
        ((index++))
    done < "$TASK_FILE"

    echo "Tasks loaded into array successfully!"
    echo "Total lines loaded: ${#tasks[@]}"
}

while true
do
    echo ""
    echo "========== TO-DO MENU =========="
    echo "1. Add Task"
    echo "2. View Tasks"
    echo "3. Edit Task"
    echo "4. Delete Task"
    echo "5. Mark Task as Completed"
    echo "6. Load Tasks into Array"
    echo "7. Exit"
    echo "================================"
    echo "Choose an option:"
    read choice

    case $choice in
        1) add_task ;;
        2) view_tasks ;;
        3) edit_task ;;
        4) delete_task ;;
        5) complete_task ;;
        6) load_tasks_array ;;
        7) echo "Exiting Program..."; break ;;
        *) echo "Invalid Choice! Please try again." ;;
    esac
done