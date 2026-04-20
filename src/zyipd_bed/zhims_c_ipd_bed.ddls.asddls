@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for IPD Bed'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
//@ObjectModel.semanticKey: [ 'patient_id' ] // Key Field to be Bold
define root view entity ZHIMS_C_IPD_BED
  provider contract transactional_query
  //    as projection on ZHIMS_I_IPD_BED2
  as projection on ZHIMS_I_IPD_BED
{


      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_IPD_ADM', element: 'patient_id' },
      //      additionalBinding: [
      //      { localElement: 'AdmId', element: 'adm_id', usage: #FILTER },
      //      { localElement: 'BedId', element: 'alloc_bed', usage: #FILTER_AND_RESULT },
      //      { localElement: 'BedType', element: 'chgbl_bed_typ', usage: #FILTER_AND_RESULT  }
      //      ]
      //      }]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key PatientId,

      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_IPD_ADM', element: 'adm_id' },
      //      additionalBinding: [{ localElement: 'PatientId', element: 'patient_id', usage: #FILTER_AND_RESULT }]
      //      }]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key AdmId,
      //
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_IPD_ADM', element: 'alloc_bed' },
      //      additionalBinding: [
      //      { localElement: 'BedType', element: 'cbed_type', usage: #FILTER_AND_RESULT  },
      //       { localElement: 'AdmId', element: 'adm_id', usage: #FILTER_AND_RESULT }
      //                                ]
      //}]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      BedId,
      BedType,
      Ratetyp,
      Availability,
      //      //      BedAsgn,
      //      ChgblBedTyp,
      //      Bdate,
      //      Btime,
      EffDate,
      EffTime,
      CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      Bednetamount,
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
      _child : redirected to composition child ZHIMS_C_IPD_BED_ITEM
}
