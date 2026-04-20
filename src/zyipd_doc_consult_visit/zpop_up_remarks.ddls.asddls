@EndUserText.label: 'Pop Up Remarks'
define abstract entity ZPOP_UP_REMARKS
  //  with parameters parameter_name : parameter_type
{
  @UI.facet: [ {
    label: 'General Information',
    id: 'Items',
    purpose: #STANDARD,
    position: 10 ,
    type: #FIELDGROUP_REFERENCE,
    targetQualifier: 'itemGroup'

  } ]

  @UI: { lineItem: [{ position: 5, label: 'Remarks', importance: #HIGH }],
           identification: [{ position: 5 }],
           selectionField: [{ position: 5 }],
           fieldGroup: [{ position: 5, label: 'Remarks', qualifier: 'itemGroup' }] }
  @UI.multiLineText: true
  @EndUserText.label: 'Remarks'
  remarks : zchar500;

}
