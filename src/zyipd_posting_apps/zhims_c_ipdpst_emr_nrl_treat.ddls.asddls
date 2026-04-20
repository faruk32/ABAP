@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Basic view for Normal Emr Treat Sheet'
}
@ObjectModel: {
  usageType.dataClass: #MIXED,
  usageType.serviceQuality: #X,
  usageType.sizeCategory: #S
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZHIMS_C_IPDPST_EMR_NRL_TREAT
  as projection on ZHIMS_I_IPDPOST_EMR_NRL_TREAT
{
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId',useForValidation: true,
       additionalBinding: [
                           { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Episodeid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',useForValidation: true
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
      Consdoc,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Rmodoc,
      @UI.multiLineText: true
      Invsord,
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
      _HDR : redirected to parent ZHIMS_C_IPD_POBILL_HD_TREAT
}
