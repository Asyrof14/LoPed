@extends('layouts.app')

@section('title', 'History — LoPed')
@section('page', 'history')

@section('content')
    <div class="container">
        <header class="page-head">
            <div class="page-head-copy">
                <h1 class="page-title">History</h1>
                <p class="page-subtitle">This is your History page</p>
            </div>
        </header>

        <div class="competition-grid" id="competition-grid" aria-live="polite"></div>
    </div>
@endsection
