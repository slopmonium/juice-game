class_name PartState
extends BlockState
## The state of a part block: which block it is part of. A block bigger than
## one cell fills its other cells with part blocks (see [Footprints]).

## The cell of the block this part belongs to.
@export var base := Vector3i.ZERO
