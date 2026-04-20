@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'proj view : IPD Sarvice Package Request'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'Patientid' ]
@Search.searchable: true
define root view entity zhims_c_zipd_spr

  provider contract transactional_query
  as projection on zhims_i_zipd_spr
  //composition of target_data_source_name as //_association_name
{
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId', useForValidation: true ,
       additionalBinding: [
       { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT }
       //       { localElement: 'name', element: 'concatenated_name', usage: #RESULT }

       ]
       } ]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       //       @ObjectModel.text.element: [ 'name' ]
  key  AdmId,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid', useForValidation: true,
       additionalBinding: [
       { localElement: 'AdmId', element: 'AdmissionId', usage: #FILTER }
       //       { localElement: 'name', element: 'concatenated_name', usage: #RESULT }

       ]
        } ]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @ObjectModel.text.element: [ 'name' ]
  key  Patientid,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
  key  Sprno,
       //       @Semantics.dateTime: true
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
  key  Zdate,
       Payerdes,
       //       @UI.hidden: true
       Payer,
       @UI.hidden: true
       Payeruhid,
       //       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'concatenated_name', useForValidation: true}]
       //       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       name,
       Manualrefno,
       Ztime,
       Zsystdate,
       Zsysttime,
       @Search.fuzzinessThreshold: 0.7
       @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DOCTORS', element:'DoctorName' } }]
       @EndUserText.quickInfo: 'Referred By'
       Refby,
       @Consumption.valueHelpDefinition: [{ entity:{
       name: 'ZVH_IPD_PRE', element: 'text'},
       distinctValues: true
       }]
       @UI.hidden: true
       Prepareby,
       @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
            contentDispositionPreference: #INLINE }
       attachment, // Pharmacy Bill Print
       @Semantics.mimeType: true
       mimetype,
       filename,
       @UI.multiLineText: true
       clinicalhist,
       @UI.hidden: true
       boolean,
       @Semantics.user.createdBy: true
       Zcreatedby,
       @Semantics.systemDateTime.createdAt: true
       Zcreatedat,
       @Semantics.user.lastChangedBy: true
       Zchngdby,
       @Semantics.systemDateTime.localInstanceLastChangedAt: true
       Zlcllastchanged,
       @Semantics.systemDateTime.lastChangedAt:  true
       Zlastchanged,
//       ExternalUser,
//       ExternalPass,
       _child : redirected to composition child zhims_c_zipd_spr_item
       //_association_name // Make association public
}
