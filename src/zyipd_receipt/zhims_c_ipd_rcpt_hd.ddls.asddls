@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Receipt Header'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_RCPT_HD
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_RCPT_HD

{
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         //         @Consumption.valueHelpDefinition: [{ entity:{name: 'YVH_IPD_RCPT_PAYTYPE', element: 'text'},
         //              distinctValues: true
         //              }]
         //         @UI.hidden: true
         @Consumption.valueHelpDefinition: [{ entity:{
         name: 'YVH_IPD_RCPT_PAYTYPE', element: 'text'}, useForValidation: true,
         distinctValues: true }]
         @EndUserText.label: 'Payment Type'
  key    Paymenttype,
  key    Receiptid,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PATIENT_REG', element: 'customerid' },useForValidation: true, distinctValues: true
         //                  additionalBinding:
         //                        [{ localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT }
         //                        ]
         }]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         Patientid,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         //         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PATIENT_POST', element: 'PatientId' },
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PATIENT_ID', element: 'PatientId' },useForValidation: true, distinctValues: true
         //         additionalBinding:
         //               [{ localElement: 'Admissionno', element: 'AdmissionId', usage: #FILTER_AND_RESULT }
         //                { localElement: 'Patname', element: 'name', usage: #FILTER_AND_RESULT }
         //               ],useForValidation: true, distinctValues: true
         }]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         Finalpid,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         //         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PATIENT_ID', element: 'PatientId' },
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',useForValidation: true, distinctValues: true
         //         additionalBinding:
         //               [{ localElement: 'Admissionno', element: 'AdmissionId', usage: #FILTER_AND_RESULT}
         //                { localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT }
         //               ],useForValidation: true, distinctValues: true
         }]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         Advpatid,
         Admissionno,
         //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PATIENT_ADM_BILL', element: 'AllocBed' }}]
         //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         Patname,
         @UI.hidden: true
         Bedno,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         Paydate,
         Paytime,
         @Semantics.amount.currencyCode : 'Cuky'
         Receiptamount,
         @Semantics.amount.currencyCode : 'Cuky'
         Billamount,
         //         @UI.hidden: true
         Rectype,
         //         @UI.hidden: true
         @Consumption.valueHelpDefinition: [{ entity:{
         name: 'YVH_BILL_TYPE', element: 'value_low'}, useForValidation: true,
         distinctValues: true }]
         @EndUserText.label: 'Bill Type'
         Billtype,
         Cuky,
         Remarks,
         @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
               contentDispositionPreference: #INLINE }
         attachment, // Pharmacy Bill Print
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
         Llastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         Zlastchanged,
         /* Associations */
         _child : redirected to composition child ZHIMS_C_IPD_RCPT_ITEM
}
