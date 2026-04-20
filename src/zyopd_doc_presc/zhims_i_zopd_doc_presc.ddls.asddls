@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Doctor Prescriptin'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZOPD_DOC_PRESC
  as select from zopd_doc_presc

  //composition of target_data_source_name as _association_name
  composition [*] of ZHIMS_I_ZOPD_DOC_MEDC as _med
  composition [*] of ZHIMS_I_ZOPD_DOC_SER  as _ser

{
  key opdbill         as Opdbill,
      prescno         as Prescno,
      patientname     as Patientname,
      payername       as Payername,
      gender          as Gender,
      patientid       as Patientid,
      opddate         as Opddate,
      doctorname      as Doctorname,
      doctorid,
      bodytemp        as Bodytemp,
      bodypres        as Bodypres,
      resprate        as Resprate,
      height          as Height,
      weight          as Weight,
      spo2            as Spo2,
      pulse           as Pulse,
      capbldgluco     as Capbldgluco,
      bmi             as Bmi,
      headcircum      as Headcircum,
      bodysur         as Bodysur,
      cheifcompl      as Cheifcompl,
      pastmedhis      as Pastmedhis,
      gcs             as Gcs,
      famsochis       as Famsochis,
      pastinves       as Pastinves,
      genexam         as Genexam,
      allergihis      as Allergihis,
      premed          as Premed,
      loclexm         as Loclexm,
      pallor          as Pallor,
      icterus         as Icterus,
      oedema          as Oedema,
      clubbing        as Clubbing,
      lymphedema      as Lymphedema,
      nutriscreen     as Nutriscreen,
      cns             as Cns,
      others          as Others,
      obggynae        as Obggynae,
      diagnosis       as Diagnosis,
      cvs             as Cvs,
      perabdomen      as Perabdomen,
      respiratory     as Respiratory,
      maternal        as Maternal,
      consermang      as Consermang,
      anyprosurgpro   as Anyprosurgpro,
      proposaladm     as Proposaladm,
      admdate         as Admdate,
      remarks         as Remarks,
      ifother         as Ifother,
      followdate      as Followdate,
      attachment      as attachment,
      mimetype        as mimetype,
      filename        as filename,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _med,
      _ser
      //    _association_name // Make association public
}
