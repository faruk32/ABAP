@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD Refund'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZIPD_RFND
  provider contract transactional_query
  as projection on ZHIMS_I_ZIPD_RFND
{

         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_IPD_RFND', element: 'Receiptid' }, useForValidation: true, distinctValues: true,
             additionalBinding: [
         //                                 { localElement: 'ZpatientId' ,element:'Patientid', usage: #FILTER_AND_RESULT  },
         //                                 { localElement: 'Finalpid' ,element:'Finalpid', usage: #FILTER_AND_RESULT  },
         //                                 { localElement: 'Advpatid' ,element:'Advpatid', usage: #FILTER_AND_RESULT  },
         //                                 { localElement: 'AdmId' ,element:'Admissionno', usage: #RESULT  },
         //                                 { localElement: 'Patientname' ,element:'Patname', usage: #FILTER  },
                                 { localElement: 'Amount' ,element:'Receiptamount', usage: #FILTER_AND_RESULT  },
                                 { localElement: 'Cuky', element: 'Cuky', usage: #FILTER_AND_RESULT  }
             ] }]
  key    Billno,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
  key    RefundNo,
         Zpatientid,
         Finalpid,
         Advpatid,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         RefundDate,
         //      @UI.hidden: true
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         Patientname,
         Billtype,
         @UI.hidden: true
         Zfname,
         @UI.hidden: true
         Zmname,
         @UI.hidden: true
         Zlname,
         //      @EndUserText.label: 'Full Name'
         //      concatenated_name,
         AdmId,
         @UI.hidden: true
         BedId,
         @Semantics.amount.currencyCode: 'Cuky'
         Amount,
         @Consumption.valueHelpDefinition: [{ entity:{
         name: 'ZVH_PAYMNT_MODE', element: 'text'},
         distinctValues: true
         }]
         PaymentMode,
         ChequeDdNo,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BANKDETAILS', element: 'BankName' }}]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         Zbank,
         @UI.multiLineText: true
         Remarks,
         ReversalReason,
         @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

          contentDispositionPreference: #INLINE }
         attachment,
         @Semantics.mimeType: true
         mimetype,
         filename,
         Cuky,
         @Semantics.user.createdBy: true
         Zcreatedby,
         @Semantics.systemDateTime.createdAt: true
         Zcreatedat,
         @Semantics.user.lastChangedBy: true
         Zchngdby,
         @Semantics.systemDateTime.localInstanceLastChangedAt: true
         Zlcllastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         Zlastchanged
}
