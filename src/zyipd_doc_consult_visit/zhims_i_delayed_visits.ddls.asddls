@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Delayed Consultation Visits'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_I_DELAYED_VISITS
  as select from ZHIMS_TF_DELAYED_VISITS
  //composition of target_data_source_name as _association_name
{
      @EndUserText: {
         label: 'Patient Id',
         quickInfo: 'Patient Id'
       }
  key patient_id,
      @EndUserText: {
        label: 'Admission Id',
        quickInfo: 'Admission Id'
      }
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_PAT_DETAILS', element: 'adm_id' },
          additionalBinding: [
          { localElement: 'patient_id', element: 'patient_id', usage:  #FILTER_AND_RESULT }
          ], useForValidation: true, distinctValues: true}]
  key adm_id,
      @EndUserText: {
        label: 'Item No',
        quickInfo: 'Item No'
      }
  key slno,
      @EndUserText: {
        label: 'Patient Name',
        quickInfo: 'Patient Name'
      }
      full_name,
      @EndUserText: {
        label: 'Doctor Name',
        quickInfo: 'Doctor Name'
      }
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true }]
      @Consumption.filter:{multipleSelections: true  }
      docname,
      @EndUserText: {
        label: 'Visit Date',
        quickInfo: 'Visit Date'
      }
      vdate,
      @EndUserText: {
        label: 'Visit Time',
        quickInfo: 'Visit Time'
      }
      vtime,
      @EndUserText: {
        label: 'Remarks',
        quickInfo: 'Remarks'
      }
      remarks,
      @EndUserText: {
        label: 'Reference Type',
        quickInfo: 'Reference Type'
      }
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_REFERENCE_TYPE_IPD_DOC', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: true }
      
      prev_ref_type,
      @EndUserText: {
        label: 'Previous visit / Admission Date',
        quickInfo: 'Previous Visit / Admission Date'
      }
      prev_date,
      @EndUserText: {
        label: 'Previous visit / Admission Time',
        quickInfo: 'Previous visit / Admission Time'
      }
      prev_time,
      @UI.hidden: true
      delay_seconds,
      @EndUserText: {
        label: 'Delay in Hours and Mintues (HH:MM)',
        quickInfo: 'Delay in Hours and Mintues (HH:MM)'
      }
      delay_display
      //    _association_name // Make association public
}
