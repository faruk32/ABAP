@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZDOC_ACCO_OPD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_DOC_ACCO_OPD
  provider contract transactional_query
  as projection on ZHIMS_I_DOC_ACCO_OPD
{
  key zuid,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EXT_HOS_DOC', element: 'DoctorId'},
            additionalBinding: [

        { localElement: 'docname', element: 'DoctorName', usage: #RESULT }
            ],useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key doctorid,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerAccountGroup'},
                additionalBinding: [
                { localElement: 'payerid', element: 'Payerid' , usage: #RESULT }
      //                { localElement: 'payer', element: 'CustomerName' , usage: #FILTER_AND_RESULT }
                ] }]
  key payercat,
      @EndUserText.label: 'Payer UHID'
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'Payerid'},
                    additionalBinding: [
                    { localElement: 'payercat', element: 'CustomerAccountGroup' , usage: #FILTER_AND_RESULT },
                    { localElement: 'payer', element: 'CustomerName' , usage: #FILTER_AND_RESULT }
                    ] }]
  key payerid,
      payer,
      docname,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' , useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      role,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_STATUS', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      typecase,
      general_per,
      cardiology,
      hematologist,
      padeatrict,
      radiation,
      radiation_fix,
      brachy,
      @Semantics.currencyCode: true
      cuky_field,

      chemo,

      pet_chrg_pat,

      //      kidneybio,

      //      retuximab,

      bladdercl,

      //      nephrouro,
      reference,

      referal_fix_rate,

      pshysiotherapy,

      //      charges_to_pat,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
