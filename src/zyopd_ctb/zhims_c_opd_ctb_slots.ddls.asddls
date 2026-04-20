@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'P view for OPD Clinic telebooking slot'
//@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_OPD_CTB_SLOTS
  as projection on ZHIMS_I_OPD_CTB_SLOTS

{
  key Doctorid,
  key Slno,
  key Bookdate,
  key Slot,
  key Location,
      //    Availability,
      Telebookingid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patient,
      @Consumption.valueHelpDefinition: [{entity.name: 'zvh_pat_info', entity.element: 'customerid' ,
        additionalBinding: [
      //      { localElement: 'Patient', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
        { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT }
        ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patientid,
      Gender,
      @EndUserText.label: 'Payer Name'
         //       @ObjectModel.text.element: [ 'payeruhid' ]
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerName'}
      //             additionalBinding: [{ localElement: 'payer', element: 'CustomerAccountGroup' , usage: #RESULT },
      //             { localElement: 'payeruhid', element: 'Payerid' , usage: #RESULT }
      //
      //              ]
                   }]
      payername,

      Mob,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_OPD_CTB
}
//where Availability = ''
