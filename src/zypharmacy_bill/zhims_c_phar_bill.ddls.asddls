@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Bill Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'ZpatientId' ]
@Search.searchable: true
@UI.badge.title.label: 'Pharmacy Bill'
define root view entity ZHIMS_C_PHAR_BILL
  provider contract transactional_query
  as projection on ZHIMS_I_PHAR_BILL
  //  composition [1..*] of ZHIMS_I_PHAR_BILL_pkg_itm as _bill_pkg_itm
  //  association [1..*] to ZHIMS_C_PHAR_DRUG_ITM     as _bill_drug_itm on $projection.ZpatientId = _bill_drug_itm.ZpatientId
{
          //      @ObjectModel.text.element: [ 'ZpatientId' ]
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_pat_info', element: 'customerid' }, useForValidation: true}]
          @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key     ZpatientId,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
  key     ZpharBillNo,

          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZHIMS_I_IPD_ADM', entity.element: 'adm_id' }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @UI.fieldGroup: [{label: 'Provisional Bill'}]
          @EndUserText.label: 'Provisional Bill'
  key     AdmId,
  key     Stlocation,
          so,
          MedMovDoc,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EXTERA_CUSTOMER_PHARBILL', entity.element: 'PatName',
          additionalBinding: [{ localElement: 'mobile', element: 'mobile' , usage: #FILTER_AND_RESULT }]}]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          PatName,
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EXTERA_CUSTOMER_PHARBILL', entity.element: 'mobile',
          additionalBinding: [{ localElement: 'PatName', element: 'PatName' , usage: #FILTER_AND_RESULT }]}]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          mobile,
          address,
          pincode,
          Payername,
          Bedid,
          Packagedets,
          Zdate,
          ZeffDate,
          ZeffTime,
          ZprvBillDesc,
          @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true,useForValidation: true }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @EndUserText.label: 'Customer Status'
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          ZcustStatus,
          @Consumption.valueHelpDefinition: [{ entity:{
          name: 'ZVH_MEDICINE_REQUIRE', element: 'text'},
          distinctValues: true, useForValidation: true
          }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          medrequired,
          indentno,
          @Consumption.valueHelpDefinition: [{ entity:{
          name: 'ZVH_INDENT_COND', element: 'value_low'},
          distinctValues: true
          }]
          indentcond,
          indentfloor,
          @Consumption.valueHelpDefinition: [{ entity:{
          name: 'ZVH_STATUS', element: 'text'},
          distinctValues: true
          }]
          indentstatus,
          indentauthcheck,
          Customer_status,
          //          @UI.hidden: true
          //cast( case when ZcustStatus = 'IPD Patien' then 'IPD' else '' end as abap_boolean) as ipdp,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_IDS', entity.element: 'IPD_ID',
          additionalBinding: [{ localElement: 'ZpatientId', element: 'UHID' , usage: #FILTER }]}]

          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @UI.fieldGroup: [{label: 'IPD Patient Id'}]
          @EndUserText.label: 'IPD Patient Id'
          ZipdPatientId,
          //          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIDE_FIELDS'
          //  virtual ipdflag :abap_boolean,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_IDS', entity.element: 'OPD_ID',
          additionalBinding: [{ localElement: 'ZpatientId', element: 'UHID' , usage: #FILTER }]}]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          ZopdPatientId,
          //          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIDE_FIELDS'
          //  virtual opdflag :abap_boolean,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_IDS', entity.element: 'REG_ID',
          additionalBinding: [{ localElement: 'ZpatientId', element: 'UHID' , usage: #FILTER }]}]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          ZregPatientId,
          //          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIDE_FIELDS'

          //  virtual regflag :abap_boolean,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PHAR_IDS', entity.element: 'EXT_ID',
          additionalBinding: [{ localElement: 'ZpatientId', element: 'UHID' , usage: #FILTER }]}]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          ZextCust,
          //          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIDE_FIELDS'
          //  virtual extflag :abap_boolean,

          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_DOCTORS', entity.element: 'DoctorName' }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @UI.fieldGroup: [{label: 'Referring Doctor'}]
          @EndUserText.label: 'Referring Doctor'
          ZrefDr,

          //          @Consumption.valueHelpDefinition: [{ entity.name: 'I_Supplier_VH', entity.element: 'Supplier' }]
          @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_DOCTORS', entity.element: 'DoctorName' }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @UI.fieldGroup: [{label: 'Hospital Doctor'}]
          @EndUserText.label: 'Hospital Doctor'
          ZhospDr,
          @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILL_SETTLE', element: 'value_low' } }]
          @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
          ZbillSetlmnt,

          @Consumption.valueHelpDefinition: [{ entity.name: 'Zvh_basedOn', entity.element: 'text' }]
          @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
          @EndUserText.label: 'Based On'
          //          @UI.hidden: true
          ZbasedOn,
          ZmanualBillNo,
          @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
          CukyField,
          @Semantics.amount.currencyCode: 'CukyField'
          ZgrossAmt,
          @Semantics.amount.currencyCode: 'CukyField'
          ZdiscAmt,
          @Semantics.amount.currencyCode: 'CukyField'
          ZnetAmt,
          @Semantics.amount.currencyCode: 'CukyField'
          zdueamt,
          @Semantics.amount.currencyCode: 'CukyField'
          ZrcptAmt,
          @Semantics.amount.currencyCode: 'CukyField'
          zcancel_amt,
          @Semantics.amount.currencyCode: 'CukyField'
          zreturn_amt,
          @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

          contentDispositionPreference: #INLINE }
          attachment, // Pharmacy Bill Print
          @Semantics.mimeType: true
          mimetype,
          filename,
          img_url,
          @Semantics.user.createdBy: true
          ZcreatedBy,
          @Semantics.systemDateTime.createdAt: true
          ZcreatedAt,
          @Semantics.user.lastChangedBy: true
          ZchangedBy,
          @Semantics.systemDateTime.localInstanceLastChangedAt: true
          Zlcllastchanged,
          @Semantics.systemDateTime.lastChangedAt: true
          Zlastchanged,
          /* Associations */
          @UI.hidden: #(HideOther)
          _drugItem    : redirected to composition child ZHIMS_C_PHAR_DRUG_ITM,
          @UI.hidden: #(HideIPD)
          _drugItemIPD : redirected to composition child ZHIMS_C_IPD_PHAR_DRUG,
//          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIMS_PHAR_CALC'
          @UI.hidden: true
          HideIPD,
//          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIMS_PHAR_CALC'
          @UI.hidden: true
          HideOther


}
