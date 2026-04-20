@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Normal Emr Treatment Sheet'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_EMR_NRL_TREAT_SHT
  provider contract transactional_query
  as projection on ZHIMS_I_EMR_NRL_TREAT_SHT
  
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId',useForValidation: true,
       additionalBinding: [
                           { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT }
      //                           { localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
      //                           { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
      //                           { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      //                           { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT },

      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Episodeid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',useForValidation: true
      //       additionalBinding: [
      //                          { localElement: 'Episodeid', element: 'AdmissionId', usage: #FILTER_AND_RESULT}]
      //                          { localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
      //                          { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
      //                          { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      //                          { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT },
      //                          { localElement: 'Bedno', element: 'alloc_bed', usage: #FILTER_AND_RESULT }]
                          }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_REFBY_EMR', element: 'text'},
        distinctValues: true
        }]
  key Refby,
      @UI.hidden: true
  key Slno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Patname,
      Age,
      Ageunit,
      Gender,
      @UI.adaptationHidden: true
      Bedno,
      //      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      //      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      //      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Consdoc,
      // 22.05.2025 FA
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false}
      Rmodoc,
      @UI.multiLineText: true
      Invsord,
      //22.05.2025 FA
      Zdate,
      Ztime,
      @UI.multiLineText: true
      Pronote,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

            contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'c_filename',

            contentDispositionPreference: #INLINE }
      c_attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      c_filename,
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
      // For External URL Access
      EpisodeNumber,
      PMSExternalUser,
      PMSExternalPass,
      PCSExternalUser,
      PCSExternalPass

}
