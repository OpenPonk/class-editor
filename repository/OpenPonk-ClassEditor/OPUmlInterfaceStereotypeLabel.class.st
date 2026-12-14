"
A stereotype label ensuring the standard <<interface>> keyword is displayed above the interface name alongside any applied stereotypes.
"
Class {
	#name : 'OPUmlInterfaceStereotypeLabel',
	#superclass : 'OPUmlStereotypesLabel',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPUmlInterfaceStereotypeLabel >> stereotypeNames [

	^ { 'interface' } , (self modelElement appliedStereotypes collect: #umlClassName)
]
