@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for IPD Surgery Material item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_SURG_MATE_I
  as projection on ZHIMS_I_IPD_SURG_MATE_I

{
  key Admid,
  @UI.hidden: true
  key Patientid,
  key Itemno,
  key Sydate,
      Sursdat,
      Surstime,
      Suredat,
      Suretime,
      @UI.hidden: true
      Matnr,
      @UI.hidden: true
      Matgrp,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZSURG_MATERIAL', entity.element: 'MaterialDescription' ,
      additionalBinding: [
                            { localElement: 'Matnr', element: 'Material', usage: #FILTER_AND_RESULT  },
                            { localElement: 'Matgrp', element: 'ProductGroup', usage: #FILTER_AND_RESULT  }
                            ],useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      //      @UI.hidden: true
      Material,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_OTROOM', entity.element: 'value_low', useForValidation: true  }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Otroom,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      Cuky,
      @Semantics.amount.currencyCode :'Cuky'
      Rate,
      Conremarks,
      Cancelrsn,
      Remarks,
      Cancel,
      Candt,
      Cancelby,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_IPD_SURG_HDR
}
