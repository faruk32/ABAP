@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD Final Bill'
//@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
//@ObjectModel.semanticKey: [ 'PatientId', 'AdmId', 'IpdBill' ]
@Search.searchable: true
//@UI.D
define root view entity ZHIMS_C_ZIPD_FBILL_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_ZIPD_FBILL_HDR
{
      //      @ObjectModel.text.element:['Patname']
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key PatientId,
  key IpdBill,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EITHER_IPD', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Either,
      //      @Consumption.valueHelpDefinition: [{ entity.name: 'ZHIMS_I_IPD_ADM', entity.element: 'adm_id'
      //      additionalBinding: [{ localElement: 'PatientId', element: 'patient_id' , usage: #FILTER}]
      //      }]
      //      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AdmId,

      Patname,
      Zdate,
      Zmdate,
      Ztime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_PATIENT_STATUS', element: 'text' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Status,
      Tparefno,
      Salesorder,
      Statuscount,
      @Semantics.amount.currencyCode: 'Cuky'
      Secamt,
      @Semantics.amount.currencyCode: 'Cuky'
      Inslimit,
      @Semantics.amount.currencyCode: 'Cuky'
      GrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      BefrGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      PackageAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      ExcessAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      ServiceCharge,
      DiscPer,
      @Semantics.amount.currencyCode: 'Cuky'
      ZdiscAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      ZnetAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      @Semantics.amount.currencyCode: 'Cuky'
      AfterdNetAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      AnnexGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      AnnexServiceCharge,
      @Semantics.amount.currencyCode: 'Cuky'
      AnnexZnetAmt,
      InaddItems,
      @Semantics.amount.currencyCode: 'Cuky'
      NonSecAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      CoPaymentAmt,
      GstinNo,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_APPROVED', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Approved,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency' }}]
      Cuky,
      @Semantics.largeObject:{ mimeType: 'promimetype', fileName: 'profilename',
       contentDispositionPreference: #INLINE }
      proattachment,
      profilename,
      @Semantics.mimeType: true
      promimetype,
      @Semantics.largeObject:{ mimeType: 'finalmimetype', fileName: 'finalfilename',
       contentDispositionPreference: #INLINE }
      finalattachment,
      finalfilename,
      @Semantics.mimeType: true
      finalmimetype,
      @Semantics.largeObject:{ mimeType: 'part2mimetype', fileName: 'part2filename',
       contentDispositionPreference: #INLINE }
      part2attachment,
      part2filename,
      @Semantics.mimeType: true
      part2mimetype,
      @Semantics.amount.currencyCode: 'Cuky'
      misbedch,
      @Semantics.amount.currencyCode: 'Cuky'
      misinvch,
      @Semantics.amount.currencyCode: 'Cuky'
      mispharch,
      @Semantics.amount.currencyCode: 'Cuky'
      misdocch,
      @Semantics.amount.currencyCode: 'Cuky'
      misequipch,
      @Semantics.amount.currencyCode: 'Cuky'
      misothch,
      @Semantics.amount.currencyCode: 'Cuky'
      misotch,
      @Semantics.amount.currencyCode: 'Cuky'
      misphconch,
      @Semantics.amount.currencyCode: 'Cuky'
      misphdpcch,
      @Semantics.amount.currencyCode: 'Cuky'
      misimpch,
      @Semantics.amount.currencyCode: 'Cuky'
      misbedsidepch,
      @Semantics.amount.currencyCode: 'Cuky'
      mispharrfnd,
      @Semantics.amount.currencyCode: 'Cuky'
      misbeddis,
      @Semantics.amount.currencyCode: 'Cuky'
      misinvdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misphardis,
      @Semantics.amount.currencyCode: 'Cuky'
      misdocdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misequipdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misothdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misotdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misphcondis,
      @Semantics.amount.currencyCode: 'Cuky'
      misimpdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misbedsidepdis,
      @Semantics.amount.currencyCode: 'Cuky'
      misgstamt,
      mischeck,
      @Semantics.amount.currencyCode: 'Cuky'
      misconnetamt,
      @Semantics.amount.currencyCode: 'Cuky'
      misconrfndamt,
      @Semantics.amount.currencyCode: 'Cuky'
      misconpayamt,
      misconcheck,
      disward_flag,
      @Semantics.amount.currencyCode: 'Cuky'
      misprodue,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _BED        : redirected to composition child ZHIMS_C_PAT_BH_BED,
      _ZBILL_HEAD : redirected to composition child ZHIMS_C_ZBILL_HEAD_ITEM,
      _SPR        : redirected to composition child ZHIMS_C_PAT_BH_SPR,
      _DOC        : redirected to composition child ZHIMS_C_PAT_BH_DOC,
      _PHARMA     : redirected to composition child ZHIMS_C_PAT_BH_PHARMA,
      _PHARRFND   : redirected to composition child ZHIMS_C_PAT_BH_PHARRFND,
      _OT         : redirected to composition child ZHIMS_C_PAT_BH_ot,
      _EXCLUDE    : redirected to composition child ZHIMS_C_PAT_BH_EXCLUDE
}
