extends Node

signal month_ended(month: int)
signal time_advanced(month: int, day: int, time_slot: int)
signal notification_posted(text: String)
