@EndUserText.label: 'Pop Up Remarks'
define abstract entity ZPOP_UP_ADDPATIENT
  //  with parameters parameter_name : parameter_type
{
  @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId' },
        additionalBinding: [
        { localElement: 'Patientid', element: 'customerid', usage:  #FILTER_AND_RESULT }
        ], useForValidation: true, distinctValues: true}]
  @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  admid     : zadm_id;
  @EndUserText.label: 'UHID'
  Patientid : zadm_id;

}
