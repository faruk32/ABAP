@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Posting bill- header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_POSTINGBILL_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_POSTINGBILL_HDR
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',
      //      additionalBinding: [{ localElement: 'AdmId', element: 'AdmissionId', usage: #FILTER }]
      //       }]
      //    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key PatientId,
  key IpdBill,
      Either,
      //    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId',
      //      additionalBinding: [{ localElement: 'PatientId', element: 'customerid' }] }]
      //    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      AdmId,
      Patname,
      Zdate,
      Ztime,
      Salesorder,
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
      Approved,
      GstinNo,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency' }}]
      Cuky,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

       contentDispositionPreference: #INLINE }
      attachment,
      filename,
      @Semantics.mimeType: true
      mimetype,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _BED       : redirected to composition child ZHIMS_C_PO_BH_BED,
      _BILL_HEAD : redirected to composition child ZHIMS_C_IPD_POSTINGBILL_HEAD,
      _SPR       : redirected to composition child ZHIMS_C_PO_BH_SPR,
      _DOC       : redirected to composition child ZHIMS_C_PO_BH_DOC,
      _PHARMA    : redirected to composition child ZHIMS_C_PO_BH_PHARMA,
      _PHARRFND  : redirected to composition child ZHIMS_C_PO_BH_PHARRFND,
      _OT        : redirected to composition child ZHIMS_C_PO_BH_ot,
      _EXCLUDE   : redirected to composition child ZHIMS_C_PO_EXCLUDE
}
