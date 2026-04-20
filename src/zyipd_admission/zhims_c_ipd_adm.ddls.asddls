@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Admission'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'adm_id' ]
@Search.searchable: true
define root view entity ZHIMS_C_IPD_ADM
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_ADM
{
      @ObjectModel.text.element: [ 'full_name' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_IPD_ADMPAT', entity.element: 'customerid' ,useForValidation: true,
      additionalBinding: [
      { localElement: 'full_name', element: 'concatenated_name', usage: #FILTER_AND_RESULT }]
      //      { localElement: 'zdob', element: 'zdob', usage: #FILTER_AND_RESULT },
      //      { localElement: 'zage', element: 'zage', usage: #FILTER_AND_RESULT },
      //      { localElement: 'zage_unit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
      //      { localElement: 'zblood_grp', element: 'zblood_grp', usage: #FILTER_AND_RESULT },
      //      { localElement: 'zgender', element: 'zgender', usage: #FILTER_AND_RESULT }]
      }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
  key adm_id,
      @EndUserText.label: 'Date of Birth'
      zdob,
      zage,
      @ObjectModel.text.element: [ 'zage' ]
      zage_unit,
      zblood_grp,
      zgender,
      @Search.fuzzinessThreshold: 0.7
      @Search.defaultSearchElement: true
      @Search.ranking: #HIGH
      @EndUserText.label: 'Full Name'
      full_name,
      adm_date,
      adm_time,
      eff_date,
      eff_time,
      fr_name,
      kp_fname,
      kp_mname,
      kp_lname,
      kp_age,
      kp_phone,
      kp2_fname,
      kp2_mname,
      kp2_lname,
      kp2_age,
      kp2_phone,
      lcl_strt,
      lcl_loc,
      lcl_pin,
      lcl_phone,
      lcl_mobile,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_RELATIONSHIP', element: 'Zrelatsh' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      rel,
      rel_fname,
      rel_mname,
      rel_lname,
      rel_strt,
      rel_loc,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_CITY', element: 'City' }, distinctValues: true}]
      rel_city,
      rel_pin,
      rel_phone,
      rel_mobile,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      ext_ref_doc,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_HOSPITAL_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      int_ref_doc,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true ,
      additionalBinding: [
      //                         { localElement: 'docdept', element: 'DoctorId', usage: #RESULT },
                         { localElement: 'adm_underid', element: 'DoctorId', usage: #RESULT }
      //                         { localElement: 'adm_underid', element: 'DoctorId', usage: #RESULT } //#FILTER_AND_RESULT
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'adm_underid']
      adm_under,
      adm_underid,
      docdept,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true ,
      additionalBinding: [

                         { localElement: 'adm_under2id', element: 'DoctorId', usage: #RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'adm_under2id' ]
      adm_under2,
      adm_under2id,
      //      @UI.hidden: true
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true ,
      additionalBinding: [

                         { localElement: 'adm_under3id', element: 'DoctorId', usage: #FILTER_AND_RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'adm_under3id' ]
      adm_under3,
      //      @UI.hidden: true
      adm_under3id,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true ,
      additionalBinding: [

                         { localElement: 'adm_under4id', element: 'DoctorId', usage: #FILTER_AND_RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'adm_under4id' ]
      adm_under4,
      @UI.hidden: true
      adm_under4id,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },useForValidation: true,distinctValues: true ,
      additionalBinding: [

                         { localElement: 'adm_under5id', element: 'DoctorId', usage: #FILTER_AND_RESULT }
      ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'adm_under5id' ]
      adm_under5,
      @UI.hidden: true
      adm_under5id,
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BEDID', element: 'Bedid' }
      //      additionalBinding: [{ localElement: 'chgbl_bed_typ', element: 'Ratetype' , usage: #FILTER_AND_RESULT }]
      ,useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Admitted Bed Id'
      alloc_bed,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BEDID', element: 'Ratetype'} }]
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'YVH_BED_TYPE', element: 'text'}, useForValidation: true,
      distinctValues: true
         }]
      chgbl_bed_typ,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'YVH_CHARGEABLE_RATE_TYPE', element: 'text'}, useForValidation: true,
      distinctValues: true
         }]
      chgbl_rate_typ,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_OCCUPATION', element: 'Occup' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      occup,
      card_no,
      name_on_card,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      retired,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ENTITLE_TO', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ent,
      office,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_FOODHABIT', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      food,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      mwater,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      news_paper,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZI_PAYER_RATE_HD', element: 'payer'},
             additionalBinding: [{ localElement: 'payeruhid', element: 'name' , usage: #FILTER_AND_RESULT },
             { localElement: 'payerid', element: 'uhid' , usage: #RESULT }
              ], useForValidation: true}]
      @ObjectModel.text.element: [ 'payeruhid' ]
      payer,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' },
      additionalBinding: [{ localElement: 'payer', element: 'payer' , usage: #RESULT },
      { localElement: 'payerid', element: 'uhid' , usage: #FILTER_AND_RESULT }
      ], useForValidation: true
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

      payeruhid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'uhid' },
      additionalBinding: [{ localElement: 'payer', element: 'payer' , usage: #FILTER_AND_RESULT },
      { localElement: 'payeruhid', element: 'name' , usage: #RESULT }
      ], useForValidation: true
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @ObjectModel.text.element: [ 'payeruhid' ]
      payerid,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAYER_DIVISION', element: 'text'},
      distinctValues: true
       }]
      division,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TPA_COR', entity.element: 'CustomerName' ,useForValidation: true,distinctValues: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      tpa,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OCCUP_TY', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ward_occ,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_INS_COM', element: 'CustomerName' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ins_com,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAT_SRC', element: 'Zpatsrc' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      pat_src,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_STATUS', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      adm_status,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILL_SETTLE', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bill_ipd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILL_SETTLE', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bill_phar,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_CARD_ASSIGN', element: 'card_type' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      card_type,
      dcard_no,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_COUNSELLOR_TY', element: 'Cnslrty' },useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcnslr,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAT_TYPE', element: 'text'},
      distinctValues: true
      }]
      pat_type,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAT_IMPR', element: 'text'},
      distinctValues: true
       }]
      pat_impr,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER', element: 'offcode' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ofc_code,
      uhid,
      inq,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAYERCAT', element: 'text'}, useForValidation: true,
      distinctValues: true
         }]
      payer_cat,
      daycare,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zdisward_vh', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      diswflag,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.largeObject:{ mimeType: 'striker_mimetype', fileName: 'striker_filename',
      contentDispositionPreference: #INLINE }
      striker_attachment,
      @Semantics.mimeType: true
      striker_mimetype,
      striker_filename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
