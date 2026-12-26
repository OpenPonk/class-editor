"
Undoable command that changes applied stereotypes on a UML element while snapshotting and restoring exact stereotype instances across undo and redo so configured tagged values are preserved.
"
Class {
	#name : 'OPUmlChangeStereotypeCommand',
	#superclass : 'OPCommand',
	#instVars : [
		'viewModel',
		'accessor',
		'newValue',
		'oldStereotypes',
		'newStereotypes'
	],
	#category : 'OpenPonk-ClassEditor-Commands',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Commands'
}

{ #category : 'instance creation' }
OPUmlChangeStereotypeCommand class >> viewModel: aViewModel accessor: anAccessor newValue: aNewValue [

	^ self new
		  viewModel: aViewModel accessor: anAccessor newValue: aNewValue;
		  yourself
]

{ #category : 'testing' }
OPUmlChangeStereotypeCommand >> affectsRootModel: aRootModel [

	(viewModel isNotNil and: [ viewModel registry isNotNil ]) ifTrue: [ ^ viewModel modelRootViewModel model == aRootModel ].
	^ self affectsModel
]

{ #category : 'private' }
OPUmlChangeStereotypeCommand >> currentAppliedStereotypes [

	^ viewModel model ifNil: [ #(  ) ] ifNotNil: [ :targetModel | targetModel appliedStereotypes asArray ]
]

{ #category : 'executing' }
OPUmlChangeStereotypeCommand >> execute [

	oldStereotypes := self currentAppliedStereotypes.
	accessor write: newValue to: viewModel.
	viewModel modelChanged.
	newStereotypes := self currentAppliedStereotypes
]

{ #category : 'executing' }
OPUmlChangeStereotypeCommand >> redo [

	self restoreStereotypes: newStereotypes
]

{ #category : 'private' }
OPUmlChangeStereotypeCommand >> restoreStereotypes: aCollection [

	| targetModel |
	targetModel := viewModel model.
	targetModel ifNil: [ ^ self ].
	[ targetModel appliedStereotypes isNotEmpty ] whileTrue: [ targetModel unapplyStereotype: targetModel appliedStereotypes first ].
	aCollection do: [ :eachStereotype | targetModel applyStereotype: eachStereotype ].
	viewModel announcer announce: OPElementFormNeedsRebuild new.
	viewModel modelChanged
]

{ #category : 'executing' }
OPUmlChangeStereotypeCommand >> undo [

	self restoreStereotypes: oldStereotypes
]

{ #category : 'initialization' }
OPUmlChangeStereotypeCommand >> viewModel: aViewModel accessor: anAccessor newValue: aNewValue [

	viewModel := aViewModel.
	accessor := anAccessor.
	newValue := aNewValue
]
