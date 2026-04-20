@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Report : Due List'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zmis_registration
  as select from ZHIMS_I_PATIENT_REG as reg
  //  association [*] to ZI_CITY             as _city  on  reg.zcity = _city.City
  //                                                   and reg.zps   = _city.PoStation
  association [*] to ZI_CITY             as _city  on
                                                       //                                                   reg.zpin_code = _city.Pincode
                                                       reg.zcity    = _city.City
                                                   and reg.zpoofice = _city.Pooffice
                                                   and reg.zpin_code = _city.Pincode
  association [*] to I_BusinessUserBasic as _BPUsr on  reg.zcreatedby = _BPUsr.UserID

{

  key zpatient_id                                       as ZpatientId, //11
  key customerid                                        as CustId,
      ztitle                                            as Ztitle,     //1
      concatenated_name                                 as pat_name,
      concat_with_space (ztitle, concatenated_name, 1 ) as tpat_name,
      concatenated_add                                  as pat_add,
      zstr_adr                                          as ZstrAdr,    //5
      zlocality                                         as Zlocality,  //6
      zpin_code                                         as ZpinCode,   //7
      zpoofice                                          as postoffice,
      zcity                                             as Zcity,      //8
      //      district                                          as district,
      zcity                                             as district,
      //      _city.State                                       as state,
      //      cast( case when provience is not initial
      //                    then  provience
      //                  when provience is initial
      //                     then  _city.State
      //                  else ''
      //            end  as zstate preserving type )            as provience,

      _city.State                                       as provience,
      //      _city.Contry                                      as Country,

      zcountry                                          as Country,
      zps                                               as Zps,        //9
      zmob                                              as Zmob,       //10
      zcard_assgn                                       as ZcardAssgn, //13
      zage                                              as age,
      zage_unit                                         as age_unit,
      zdob                                              as Dob,
      zgender                                           as gender,
      zcreatedat                                        as CreatedAt,
      zvalid_from                                       as valid_from,
      zcreatedby                                        as CreatedByUsrID,
      _BPUsr.PersonFullName                             as CreatedByUsrName,
      _city,
      _BPUsr

      //      externalcustomer  as Externalcustomer,
      //      customerid        as Customerid,          //12
      //      zloc_detl         as ZlocDetl,            //9
      //      zvalid_from       as ZvalidFrom,
      //      zvalid_to         as ZvalidTo,
      //      ztitle            as Ztitle,              //1
      //      zfname            as Zfname,              //2
      //      zmname            as Zmname,              //3
      //      zlname            as Zlname,              //4
      //      concatenated_name as ConcatenatedName,
      //      concatenated_add  as ConcatenatedAdd,
      //      zmarital_status   as ZmaritalStatus,
      //      zreligion         as Zreligion,
      //      zdob              as Zdob,
      //      zaccu_dob         as ZaccuDob,
      //      zage              as Zage,
      //      zage_unit         as ZageUnit,
      //      zethnicity        as Zethnicity,
      //      zblood_grp        as ZbloodGrp,
      //      zgender           as Zgender,
      //      zpattype          as Zpattype,
      //      zaadhar_no        as ZaadharNo,
      //      zpassport         as Zpassport,
      //      zcard_assgn       as ZcardAssgn,          //13
      //      zreg_typ          as ZregTyp,
      //      zstr_adr          as ZstrAdr,             //5
      //      zlocality         as Zlocality,           //6
      //      zcity             as Zcity,               //8
      //      zpin_code         as ZpinCode,            //7
      //      zps               as Zps,                 //9
      //      zmob              as Zmob,                //10
      //      zemail            as Zemail,
      //      ziscontaddr       as Ziscontaddr,
      //      zcstr_adr         as ZcstrAdr,
      //      zccity            as Zccity,
      //      zcpin_code        as ZcpinCode,
      //      zcps              as Zcps,
      //      zcphone_no        as ZcphoneNo,
      //      zcemail           as Zcemail,
      //      zisofcaddr        as Zisofcaddr,
      //      zostr_adr         as ZostrAdr,
      //      zolocality        as Zolocality,
      //      zocity            as Zocity,
      //      zopin_code        as ZopinCode,
      //      zops              as Zops,
      //      zophone_no        as ZophoneNo,
      //      zoemail           as Zoemail,
      //      zernam            as Zernam,
      //      zerdat            as Zerdat,
      //      ztime             as Ztime,               //12
      //      zpoststatus       as Zpoststatus,
      //      zlcllastchanged   as Zlcllastchanged,
      //      zlastchanged      as Zlastchanged

}
