@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for IPD Discharge med'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_DISCH_MED
  as projection on ZHIMS_I_IPD_DISCH_MED
{
      @Search.defaultSearchElement: true
  key patient_id,
  key adm_id,
  key discharge_id,
  key itemno,
      @UI.hidden: true
      zmatnr,
      //     @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_MEDICINE', element: 'Description'},
      //      distinctValues: true,
      //      additionalBinding: [{ localElement: 'zmatnr' , element: 'Material' , usage: #RESULT }]
      //      }]
      @UI.hidden: true
      zmaktx,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DIS_SUMM_DRUG', element: 'Productstatus'},
        additionalBinding: [
//                            { localElement: 'molecule' , element: 'Moleculedes' , usage: #FILTER_AND_RESULT },
                            { localElement: 'zmatnr' , element: 'Matnr' , usage: #RESULT },
                            { localElement: 'zmaktx' , element: 'Maktx' , usage: #RESULT }],
                            
       useForValidation: true, distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Drug Form'
      drug,
//      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_DIS_SUMM_DRUG', element: 'Moleculedes'},
//        additionalBinding: [
//                            { localElement: 'drug' , element: 'Productstatus' , usage: #FILTER }
//                            { localElement: 'zmatnr' , element: 'Matnr' , usage: #RESULT },
//                            { localElement: 'zmaktx' , element: 'Maktx' , usage: #RESULT }
//        ],
//         useForValidation: true, distinctValues: true}]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      molecule,
      dose,
      //      @Consumption.valueHelpDefinition: [{ entity:{
      //        name: 'ZVH_MED_ROUTE', element: 'text'},
      //        distinctValues: true
      //        }]
      route,
      //      @Consumption.valueHelpDefinition: [{ entity:{
      //        name: 'ZVH_MED_DOSAGE', element: 'text'},
      //        distinctValues: true
      //        }]
      freq_time,
      @UI.hidden: true
      meal_time,
      //      @Consumption.valueHelpDefinition: [{ entity:{
      //        name: 'ZVH_MED_DURN', element: 'text'},
      //        distinctValues: true
      //        }]
      durn,
      last_got_on,

      ndose,
      @UI.multiLineText: true
      @UI.hidden: true
      note,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      /* Associations */
      _summ5 : redirected to parent ZHIMS_C_IPD_DISCH_SUMM
}
