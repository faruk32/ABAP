@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Composite View: Advanced Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZPHAR_ADV_RCPT
  provider contract transactional_query
  as projection on ZHIMS_I_ZPHAR_ADV_RCPT
{


      //  @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PHAR_BILL', element: 'ZpharBillNo' },
      //    additionalBinding: [{ localElement: 'ZpatientId', element: 'ZpatientId', usage: #RESULT }]        }]
      //  @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_RCPT', entity.element: 'ZpharBillNo',
      additionalBinding: [{ localElement: 'ZpatientId', element: 'CustomerId' , usage: #FILTER_AND_RESULT },
                          { localElement: 'Zfname', element: 'PATFNAME', usage: #FILTER_AND_RESULT },
                          { localElement: 'Zmname', element: 'PATMNAME', usage: #FILTER_AND_RESULT },
                          { localElement: 'Zlname', element: 'PATLNAME', usage: #FILTER_AND_RESULT }],
      useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key BillNo,
      @Search.defaultSearchElement: true 
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_RCPT', entity.element: 'CustomerId' ,
      additionalBinding: [{ localElement: 'BillNo', element: 'ZpharBillNo',usage: #FILTER }],
                          
                                          useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key ZpatientId,
  key Advrcptno,
      Zfname,
      Zmname,
      Zlname,
      @EndUserText.label: 'Full Name'
      concatenated_name,
      Zdate,
      Ztime,
      @Semantics.amount.currencyCode: 'Cuky'
      RecptAmt,
      ZrevslResn,
      Cuky,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _ph_adv_rcpt_itm : redirected to composition child ZHIMS_C_ZPHAR_ADV_RCPT_ITEM
}
