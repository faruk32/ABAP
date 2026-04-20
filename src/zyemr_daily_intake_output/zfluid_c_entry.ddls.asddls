@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Fluid Entries'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true


define view entity zfluid_c_entry
as projection on zfluid_i_entry
{
//    @UI.hidden: true
    key patientid,
//    @UI.hidden: true
    key entrydate,
    @UI.hidden:true 
    key zuuid,
     @EndUserText.label:'Time'
    time ,
    @EndUserText.label: 'Oral/RT'
    oral_rt,
    @EndUserText.label: 'Blood'
    blood,
    @EndUserText.label: 'T.P.N'
    tpn,
    @EndUserText.label: 'Medicine'
    medicine,
    @EndUserText.label: 'Medicine Amount'
    medicine_amt,
    @EndUserText.label: 'I/V Fluid'
    iv_fluid,
    @EndUserText.label: 'I/V Fluid Amount'
    iv_fluid_amt,
    @EndUserText.label: 'Total Intake'
    intake_total,
    @EndUserText.label: 'Urine'
    urine,
    @EndUserText.label: 'R.T ASP'
    rt_asp,
    @EndUserText.label: 'Stool'
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    stool,
    @EndUserText.label: 'Vomit'
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    vomit,
    @EndUserText.label: 'Drain1'
    drain1,
    @EndUserText.label: 'Drain2'
    drain2,
    @EndUserText.label: 'Total Output'
    output_total ,
    _patientinfo : redirected to parent zfluid_c_patient
  
}
