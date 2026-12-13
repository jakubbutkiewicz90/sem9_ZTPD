-- zad 1

create table movies
   as
      select *
        from ztpd.movies;

-- zad 2

DESCRIBE movies;

-- zad 3

select id,
       title
  from movies
 where cover is null;

-- zad 4

select id,
       title,
       dbms_lob.getlength(cover) as filesize
  from movies
 where cover is not null;

-- zad 5

select id,
       title,
       dbms_lob.getlength(cover) as filesize
  from movies
 where cover is null;

-- zad 6

select directory_name,
       directory_path
  from all_directories
 where directory_name = 'TPD_DIR';

-- zad 7

update movies
   set cover = empty_blob(),
       mime_type = 'image/jpeg'
 where id = 66;

commit;

-- zad 8

select id,
       title,
       dbms_lob.getlength(cover) as filesize
  from movies
 where id in ( 65,
               66 );

-- zad 9

declare
   v_bfile bfile := bfilename(
      'TPD_DIR',
      'escape.jpg'
   );
   v_blob  blob;
begin
   select cover
     into v_blob
     from movies
    where id = 66
   for update;

   dbms_lob.fileopen(
      v_bfile,
      dbms_lob.file_readonly
   );
   dbms_lob.loadfromfile(
      v_blob,
      v_bfile,
      dbms_lob.getlength(v_bfile)
   );
   dbms_lob.fileclose(v_bfile);
   commit;
end;
/

-- zad 10

create table temp_covers (
   movie_id  number(12),
   image     bfile,
   mime_type varchar2(50)
);

-- zad 11

insert into temp_covers (
   movie_id,
   image,
   mime_type
) values
   ( 65,
     bfilename(
        'TPD_DIR',
        'eagles.jpg'
     ),
     'image/jpeg' );

commit;

-- zad 12

select movie_id,
       dbms_lob.getlength(image) as filesize
  from temp_covers;

-- zad 13

declare
   v_bfile     bfile;
   v_mime_type varchar2(50);
   v_blob      blob;
begin
   select image,
          mime_type
     into
      v_bfile,
      v_mime_type
     from temp_covers
    where movie_id = 65;

   dbms_lob.createtemporary(
      v_blob,
      true
   );
   dbms_lob.fileopen(
      v_bfile,
      dbms_lob.file_readonly
   );
   dbms_lob.loadfromfile(
      v_blob,
      v_bfile,
      dbms_lob.getlength(v_bfile)
   );
   dbms_lob.fileclose(v_bfile);
   update movies
      set cover = v_blob,
          mime_type = v_mime_type
    where id = 65;

   dbms_lob.freetemporary(v_blob);
   commit;
end;
/

-- zad 14

select id as movie_id,
       dbms_lob.getlength(cover) as filesize
  from movies
 where id in ( 65,
               66 );

-- zad 15

drop table movies;

-- zad 16

create table dokumenty (
   id       number(12) primary key,
   dokument clob
);

-- zad 17

declare
   v_clob clob;
begin
   for i in 1..10000 loop
      v_clob := v_clob || 'Oto tekst. ';
   end loop;

   insert into dokumenty (
      id,
      dokument
   ) values
      ( 1,
        v_clob );

   commit;
end;
/

-- zad 18

select *
  from dokumenty;

select id,
       upper(dokument)
  from dokumenty;

select id,
       length(dokument)
  from dokumenty;

select id,
       dbms_lob.getlength(dokument)
  from dokumenty;

select id,
       substr(
          dokument,
          5,
          1000
       )
  from dokumenty;

select id,
       dbms_lob.substr(
          dokument,
          1000,
          5
       )
  from dokumenty;

-- zad 19

insert into dokumenty (
   id,
   dokument
) values
   ( 2,
     empty_clob() );

-- zad 20

insert into dokumenty (
   id,
   dokument
) values
   ( 3,
     null );

commit;

-- zad 21

select *
  from dokumenty;

select id,
       upper(dokument)
  from dokumenty;

select id,
       length(dokument)
  from dokumenty;

select id,
       dbms_lob.getlength(dokument)
  from dokumenty;

select id,
       substr(
          dokument,
          5,
          1000
       )
  from dokumenty;

select id,
       dbms_lob.substr(
          dokument,
          1000,
          5
       )
  from dokumenty;

-- zad 22

   SET SERVEROUTPUT ON;

declare
   v_bfile        bfile := bfilename(
      'TPD_DIR',
      'dokument.txt'
   );
   v_clob         clob;
   v_dest_offset  integer := 1;
   v_src_offset   integer := 1;
   v_lang_context integer := 0;
   v_warning      integer := null;
begin
   select dokument
     into v_clob
     from dokumenty
    where id = 2
   for update;

   dbms_lob.fileopen(
      v_bfile,
      dbms_lob.file_readonly
   );
   dbms_lob.loadclobfromfile(
      dest_lob     => v_clob,
      src_bfile    => v_bfile,
      amount       => dbms_lob.lobmaxsize,
      dest_offset  => v_dest_offset,
      src_offset   => v_src_offset,
      bfile_csid   => 0,
      lang_context => v_lang_context,
      warning      => v_warning
   );
   dbms_lob.fileclose(v_bfile);
   commit;
   dbms_output.put_line('Status operacji kopiowania: ' || v_warning);
end;
/

-- zad 23

update dokumenty
   set
   dokument = to_clob(bfilename(
      'TPD_DIR',
      'dokument.txt'
   ))
 where id = 3;

commit;

-- zad 24

select *
  from dokumenty;

-- zad 25

select id,
       dbms_lob.getlength(dokument) as rozmiar
  from dokumenty;

-- zad 26

drop table dokumenty;