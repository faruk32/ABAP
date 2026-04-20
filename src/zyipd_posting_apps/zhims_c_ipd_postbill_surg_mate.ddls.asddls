@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_SURG_MATE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SURG_MATE
  as projection on ZHIMS_I_IPD_POSTBILL_SURG_MATE
{
  key admid,
      @UI.hidden: true
  key patientid,
  key itemno,
  key sydate,
      sursdat,
      surstime,
      suredat,
      suretime,
      @UI.hidden: true
      matnr,
      @UI.hidden: true
      matgrp,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZSURG_MATERIAL', entity.element: 'MaterialDescription' ,
      additionalBinding: [
                            { localElement: 'matnr', element: 'Material', usage: #FILTER_AND_RESULT  },
                            { localElement: 'matgrp', element: 'ProductGroup', usage: #FILTER_AND_RESULT  }
                            ],useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      //      @UI.hidden: true
      material,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_OTROOM', entity.element: 'value_low', useForValidation: true  }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      otroom,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      cuky,
      @Semantics.amount.currencyCode :'Cuky'
      rate,
      conremarks,
      cancel_rsn,
      remarks,
      cancel,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR  : redirected to parent ZHIMS_C_IPD_PROBILL_SURG_DTLS,
      _ROOT : redirected to ZHIMS_C_IPD_POBILL_HD_SURGERY
}
