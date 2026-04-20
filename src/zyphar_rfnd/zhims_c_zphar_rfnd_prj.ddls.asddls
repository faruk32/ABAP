@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Refund HDR'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZPHAR_RFND_PRJ
  provider contract transactional_query
  as projection on ZHIMS_I_zphar_rfnd
{

               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          Zrefund,
               @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_RFND', entity.element: 'ZpharBillNo',
                       additionalBinding: [{ localElement: 'UHID', element: 'ZpatientId' , usage: #FILTER_AND_RESULT } ]
                        }]
               @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          zrfndBillNo,
               @Search.defaultSearchElement: true
               @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_RFND', entity.element: 'ZpatientId',
                        additionalBinding: [{ localElement: 'zrfndBillNo', element: 'ZpharBillNo' , usage: #FILTER } ]
                         }]
               //          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
               UHID,
               ZpatientId,
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
               ZpatientName,
               payername,
               //         zfname,
               //         zmname,
               //         zlname,
               ZcustStatus,
               Zdate,
               Ztime,

               @Semantics.amount.currencyCode: 'Cuky'

               Amount,
               @Semantics.amount.currencyCode: 'Cuky'
               //         @ObjectModel.text.element: [ 'TotalRefAmt' ]
               TotalRefAmt,
               @Semantics.amount.currencyCode: 'Cuky'
               //         @ObjectModel.text.element: [ 'FinalAdjBillAmt' ]
               FinalAdjBillAmt,
               @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PAYMNT_MODE', entity.element: 'text' }]
               @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
               ZpaymntMode,
               ChequeDdNo,
               ZtranDate,
               @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BANKDETAILS', element: 'BankName' }}]
               @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
               Zbank,
               ZrevslResn,
               Cuky,
               Stdrefundno,
               @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

               contentDispositionPreference: #INLINE }
               attachment,
               @Semantics.mimeType: true
               mimetype,
               filename,
               @Semantics.user.createdBy: true
               Zcreatedby,
               @Semantics.systemDateTime.createdAt: true
               Zcreatedat,
               @Semantics.user.lastChangedBy: true
               Zchngdby,
               @Semantics.systemDateTime.localInstanceLastChangedAt: true
               Zlcllastchanged,
               @Semantics.systemDateTime.lastChangedAt: true
               Zlastchanged,
               /* Associations */
               _phar_rfnd_item    : redirected to composition child ZHIMS_C_ZPHAR_RFND_ITEM_PRJ,
               _PHAR_RFND_PARTIAL : redirected to composition child ZHIMS_C_PHAR_REFUND_PARTIAL
}
