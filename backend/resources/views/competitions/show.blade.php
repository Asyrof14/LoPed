@extends('layouts.app')

@section('title', 'Competition Detail — LoPed')
@section('page', 'detail')
@section('body-attributes')
    data-lomba-id="{{ $lombaId }}"
@endsection

@section('content')
    <div class="container">
        <div class="detail-wrap" id="detail-root" aria-live="polite"></div>
    </div>
@endsection
