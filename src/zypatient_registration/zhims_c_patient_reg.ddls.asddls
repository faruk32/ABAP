@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for Patient Registration'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'customerid','zfname', 'zlname' ]
@Search.searchable: true
define root view entity ZHIMS_C_PATIENT_REG
  provider contract transactional_query
  as projection on ZHIMS_I_PATIENT_REG
{


  key zpatient_id,
      //      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_C_OPD_CTB', element: 'Zcustid'},
      //      additionalBinding: [{ localElement: 'zfname', element: 'Zfname', usage: #RESULT  },
      //                          { localElement: 'zmname', element: 'Zmname', usage: #RESULT  },
      //                          { localElement: 'zlname', element: 'Zlname', usage: #RESULT  },
      //                          { localElement: 'customerid', element: 'Zpatientid', usage: #RESULT  },
      //                          { localElement: 'zmob', element: 'Zmob', usage: #RESULT  }
      //      ] }]
      //      @EndUserText.quickInfo: 'Enter External Customer If it is CTB.'
      @UI.hidden: true
      externalcustomer,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
      customerid, //UHID
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      zloc_detl,
      zvalid_from,
      zvalid_to,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_TITLE', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      ztitle,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      zfname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
      zmname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #MEDIUM
      zlname,
      @EndUserText.label: 'Full Name'
      //      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      //      @Search.ranking: #HIGH
      concatenated_name,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MARITALSTATS', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      zmarital_status,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_RELIGION', element: 'religion' },
      distinctValues: true, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zreligion,
      zdob,
      zaccu_dob,
      zage,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_AGE_UNIT', element: 'text'},
      distinctValues: true, useForValidation: true
      }]
      zage_unit,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_ETHNICITY', element: 'Zethnicity' },distinctValues: true, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zethnicity,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_BLOODGROUP', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      zblood_grp,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_GENDER', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      zgender,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAT_TYPE', element: 'text'},
      distinctValues: true, useForValidation: true
      }]
      zpattype,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_COUNTRY', element: 'Country' },
      distinctValues: true, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcountry,
      zaadhar_no,
      zpassport,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_CARD_ASSIGN', element: 'card_type' },
      distinctValues: true, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcard_assgn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_REGTYPE', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      zreg_typ,
      @Semantics.address.street: true
      zstr_adr,

      zlocality,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_CITY', element: 'City' }, distinctValues: true}]
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'City' }, useForValidation: true, distinctValues: true,
      additionalBinding: [
                          { localElement: 'zpin_code', element: 'Pincode' , usage: #FILTER},
                          { localElement: 'zpoofice', element: 'Pooffice' , usage: #RESULT}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.city:  true
      zcity,
      @EndUserText.label: 'Address'
      //      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      //      @Search.ranking: #HIGH
      concatenated_add,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pincode' }, useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zcity', element: 'City' , usage: #FILTER_AND_RESULT},
                          { localElement: 'zpoofice', element: 'Pooffice' , usage: #FILTER_AND_RESULT}
//                                { localElement: 'provience', element: 'State' , usage: #FILTER_AND_RESULT}
                          ]
                          }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.zipCode:  true
      zpin_code,
      district,
      provience,
      //      { localElement: 'provience', element: 'State' , usage: #RESULT}]}]
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_POLICE_STATION', element: 'PoStation' },  useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zps,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pooffice' },  useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zcity', element: 'City' , usage: #FILTER},
                          { localElement: 'zpin_code', element: 'Pincode' , usage: #FILTER}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpoofice,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      zmob,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      zmob2,
      zemail,

      ziscontaddr,
      zcstr_adr,
      zclocality,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'City' }, useForValidation: true, distinctValues: true,
      additionalBinding: [
                          { localElement: 'zcpin_code', element: 'Pincode' , usage: #FILTER},
                          { localElement: 'zcpoofice', element: 'Pooffice' , usage: #RESULT}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.city:  true
      zccity,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pincode' }, useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zccity', element: 'City' , usage: #FILTER_AND_RESULT},
                          { localElement: 'zcpoofice', element: 'Pooffice' , usage: #FILTER_AND_RESULT}
//                                { localElement: 'provience', element: 'State' , usage: #FILTER_AND_RESULT}
                          ]
                          }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.zipCode:  true
      zcpin_code,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_POLICE_STATION', element: 'PoStation' },  useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcps,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pooffice' },  useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zccity', element: 'City' , usage: #FILTER},
                          { localElement: 'zcpin_code', element: 'Pincode' , usage: #FILTER}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zcpoofice,
      zcphone_no,
      zcemail,

      zisofcaddr,
      zostr_adr,
      zolocality,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'City' }, useForValidation: true, distinctValues: true,
      additionalBinding: [
                          { localElement: 'zopin_code', element: 'Pincode' , usage: #FILTER},
                          { localElement: 'zopoofice', element: 'Pooffice' , usage: #RESULT}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.city:  true
      zocity,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pincode' }, useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zocity', element: 'City' , usage: #FILTER_AND_RESULT},
                          { localElement: 'zopoofice', element: 'Pooffice' , usage: #FILTER_AND_RESULT}
//                                { localElement: 'provience', element: 'State' , usage: #FILTER_AND_RESULT}
                          ]
                          }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Semantics.address.zipCode:  true
      zopin_code,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_POLICE_STATION', element: 'PoStation' },  useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zops,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_ADDRESS', element: 'Pooffice' },  useForValidation: true, distinctValues: true,
      additionalBinding: [{ localElement: 'zocity', element: 'City' , usage: #FILTER},
                          { localElement: 'zopin_code', element: 'Pincode' , usage: #FILTER}
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zopoofice,
      zophone_no,
      zoemail,
      zernam,
      zerdat,
      ztime,
      //      PostStatus,
      zpoststatus,
      boolean,
      //      @Consumption.filter.hidden: true
      //      @ObjectModel.readOnly: true

      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

       contentDispositionPreference: #INLINE }
      attachment,
      filename,
      @Semantics.mimeType: true
      mimetype,
      @Semantics.largeObject:{ mimeType: 'ppmimetype', fileName: 'ppfilename',
       contentDispositionPreference: #INLINE }
      ppattachment,
      @Semantics.mimeType: true
      ppmimetype,
      ppfilename,
      // 1. Apply dynamic hiding to newuhid
      @UI.hidden: #(is_newuhid_hidden)
      newuhid,
      
      // 2. Expose the flag but keep it completely hidden from the UI itself
      @UI.hidden: true 
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CALC_NEWUHID_HIDDEN'
      is_newuhid_hidden,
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
