class_name BlockCatalog
extends Resource
## The list of every block type in the game. Numeric ids are assigned in this
## order (air is always 0), so append new blocks at the end once saves exist.

@export var blocks: Array[BlockType] = []
