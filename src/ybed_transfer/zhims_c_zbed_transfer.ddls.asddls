@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Bed Transfer'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZBED_TRANSFER
  provider contract transactional_query
  as projection on ZHIMS_I_ZBED_TRANSFER
{
      @Consumption.valueHelpDefinition: [{entity.name: 'ZHIMS_I_IPD_ADM', entity.element: 'adm_id' ,
            additionalBinding: [
            { localElement: 'PatientId', element: 'patient_id', usage: #FILTER_AND_RESULT },
            { localElement: 'FullName', element: 'full_name', usage: #FILTER_AND_RESULT },
            { localElement: 'AdmDate', element: 'adm_date', usage: #FILTER_AND_RESULT },
            { localElement: 'AdmTime', element: 'adm_time', usage: #FILTER_AND_RESULT },
            { localElement: 'AssgnedBedid', element: 'alloc_bed', usage: #FILTER_AND_RESULT },
            { localElement: 'AssgnedBedType', element: 'chgbl_bed_typ', usage: #FILTER_AND_RESULT }
            ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key AdmId,
  key PatientId,
  key ItmNo,
      FullName,
      AdmDate,
      AdmTime,
      AssgnedBedid,
      AssgnedBedType,
      AssgnedFrmDt,
      AssgnedFrmTm,
      TrnsfrdBedid,
      TrnsfrdBedType,
      TrnsfrdOnDt,
      TrnsfrdOnTm,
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
      //      Zcreatedby,
      //      Zcreatedat,
      //      Zchngdby,
      //      Zlcllastchanged,
      //      Zlastchanged
}
