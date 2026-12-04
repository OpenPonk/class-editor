"
I am a unit test class verifying the correct serialization and deserialization of UML models to and from XMI and STON formats by OPUmlModelSerializer.
"
Class {
	#name : 'OPUmlModelSerializerTest',
	#superclass : 'OPModelSerializerTest',
	#category : 'OpenPonk-ClassEditor-Tests-Persistence',
	#package : 'OpenPonk-ClassEditor-Tests',
	#tag : 'Persistence'
}

{ #category : 'accessing' }
OPUmlModelSerializerTest >> newModel [
	^ OPUmlExamples exampleSimpleAssociation
]

{ #category : 'accessing' }
OPUmlModelSerializerTest >> serializerClass [
	^ OPUmlModelWithAltSpecURIsSerializer
]

{ #category : 'tests' }
OPUmlModelSerializerTest >> testMetadataAndFormatIdentifiers [

	self assert: OPUmlModelSerializer exportVersion equals: 1.
	self assert: OPUmlModelSerializer formatName equals: #xmi.
	self assert: OPUmlModelSerializer minImportVersion equals: 1.
	self assertCollection: OPUmlModelSerializer fileExtensions hasSameElements: #( #xml #xmi ).
	self assert: OPUmlModelUmlXmiSerializer formatName equals: #'uml-xmi'.
	self assert: OPUmlModelWithAltSpecURIsSerializer exportVersion equals: 2
]

{ #category : 'tests' }
OPUmlModelSerializerTest >> testNoNames [

	serializer serializeModel: model to: stream.
	model name: nil.
	self
		should: [ serializer serializeModel: model to: stream ]
		raise: AssertionFailure
		description: 'Serialization should fail because model must have a name'.
	model name: ''.
	self
		should: [ serializer serializeModel: model to: stream ]
		raise: AssertionFailure
		description: 'Serialization should fail because model must have a name'.
	model name: 'Test'.
	serializer serializeModel: model to: stream.
	model packagedElements first name: nil.
	self
		should: [ serializer serializeModel: model to: stream ]
		raise: AssertionFailure
		description: 'Serialization should fail because classes must have a name'.
	model packagedElements first name: ''.
	self
		should: [ serializer serializeModel: model to: stream ]
		raise: AssertionFailure
		description: 'Serialization should fail because classes must have a name'
]

{ #category : 'tests' }
OPUmlModelSerializerTest >> testRoundtrip [
	| newModel |
	serializer serializeModel: model to: stream.
	newModel := serializer materializeModelFrom: stream.
	self deny: newModel identicalTo: model.
	self
		assert: (newModel packagedElements collect: #name)
		equals: (model packagedElements collect: #name)
]

{ #category : 'tests' }
OPUmlModelSerializerTest >> testRoundtrip51StyleXmiPopulatesDerivedPropertiesAndOmitsThemOnExport [

	| legacyXmi loadedModel loadedClassA loadedClassB loadedAssociation exportedXmi |
	legacyXmi := '<?xml version="1.0" encoding="UTF-8"?>
<xmi:XMI xmlns:xmi="http://www.omg.org/spec/XMI/20131001" xmlns:uml="http://www.omg.org/spec/UML/20131001">
  <uml:Package xmi:type="uml:Package" xmi:id="pkg1" name="LegacyModel">
    <packagedElement xmi:type="uml:Class" xmi:id="clsA" name="ClassA"/>
    <packagedElement xmi:type="uml:Class" xmi:id="clsB" name="ClassB"/>
    <packagedElement xmi:type="uml:Association" xmi:id="assoc1" name="Links" memberEnd="endA endB">
      <ownedEnd xmi:type="uml:Property" xmi:id="endA" name="a" type="clsA" association="assoc1"/>
      <ownedEnd xmi:type="uml:Property" xmi:id="endB" name="b" type="clsB" association="assoc1"/>
    </packagedElement>
  </uml:Package>
</xmi:XMI>'.

	self assert: serializer class exportVersion equals: 2.
	loadedModel := serializer materializeModelFrom: legacyXmi readStream.
	loadedClassA := loadedModel ownedTypes detect: [ :each | each name = 'ClassA' ].
	loadedClassB := loadedModel ownedTypes detect: [ :each | each name = 'ClassB' ].
	loadedAssociation := loadedModel ownedTypes detect: [ :each | each name = 'Links' ].

	self assert: loadedClassA owner identicalTo: loadedModel.
	self assert: loadedAssociation owner identicalTo: loadedModel.
	self assertCollection: loadedModel ownedElements hasSameElements: {
			loadedClassA.
			loadedClassB.
			loadedAssociation }.
	self assert: (loadedAssociation memberEnds collect: #name as: Array) equals: #( 'a' 'b' ).
	self assert: (loadedAssociation ownedEnds collect: #name as: Array) equals: #( 'a' 'b' ).
	self assertCollection: loadedAssociation endTypes hasSameElements: {
			loadedClassA.
			loadedClassB }.

	exportedXmi := serializer serializeModel: loadedModel.
	self
		assert: (exportedXmi includesSubstring: 'http://www.omg.org/spec/UML/20131001')
		description: 'Exported XMI must keep UML 2.5 URI'.
	self
		deny: (exportedXmi includesSubstring: 'ownedElement')
		description: 'Exported XMI must not serialize derived union ownedElements'.
	self deny: (exportedXmi includesSubstring: 'ownedType') description: 'Exported XMI must not serialize derived ownedTypes'.
	self deny: (exportedXmi includesSubstring: 'endType') description: 'Exported XMI must not serialize derived endTypes'
]
