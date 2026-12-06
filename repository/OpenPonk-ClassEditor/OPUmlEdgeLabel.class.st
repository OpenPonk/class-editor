"
A specialized text label attached to UML connection edges, enforcing minimum distance constraints to prevent line overlapping.
"
Class {
	#name : 'OPUmlEdgeLabel',
	#superclass : 'OPEdgeLabel',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'adding' }
OPUmlEdgeLabel >> defaultAnchorConstraintPosition [

	^ OPRSAnchorConstraintBalanceReference balance: 0.5
]

{ #category : 'adding' }
OPUmlEdgeLabel >> defaultMinDistance [

	^ 5
]
