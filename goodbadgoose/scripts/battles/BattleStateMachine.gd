class_name BattleStateMachine
extends Node

signal state_changed(old_state: BattleState, new_state: BattleState)
signal state_entered(state: BattleState)
signal state_exited(state: BattleState)

enum BattleState {
    INITIALIZING,      # Loading battle data
    INTRO,             # Battle start animation
    TURN_START,        # Beginning of turn
    PLAYER_INPUT,      # Waiting for player action
    ENEMY_THINKING,    # Enemy AI deciding
    TARGETING,         # Selecting targets
    ACTION_EXECUTING,  # Action in progress
    TURN_END,          # End of turn processing
    VICTORY,           # Battle won
    DEFEAT,            # Battle lost
    EXITING            # Cleaning up
}

var current_state: BattleState = BattleState.INITIALIZING
var previous_state: BattleState = BattleState.INITIALIZING

func change_state(new_state: BattleState) -> void:
    if current_state == new_state:
        return
    
    print("[BattleStateMachine] %s → %s" % [
        BattleState.keys()[current_state], 
        BattleState.keys()[new_state]
    ])
    
    state_exited.emit(current_state)
    previous_state = current_state
    current_state = new_state
    state_entered.emit(current_state)
    state_changed.emit(previous_state, current_state)

func is_in_state(state: BattleState) -> bool:
    return current_state == state

func can_trigger_action() -> bool:
    return current_state in [BattleState.PLAYER_INPUT, BattleState.ENEMY_THINKING]

func can_cancel() -> bool:
    return current_state in [BattleState.PLAYER_INPUT, BattleState.TARGETING]

func is_busy() -> bool:
    return current_state in [BattleState.ACTION_EXECUTING, BattleState.TURN_END]