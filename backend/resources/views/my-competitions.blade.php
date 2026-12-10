@extends('layouts.app')

@section('title', 'My Own Competition — LoPed')
@section('page', 'my')

@section('content')
    <div class="container">
        <header class="page-head">
            <div class="page-head-copy">
                <h1 class="page-title">My Own Competition</h1>
                <p class="page-subtitle">This is your own competition page</p>
            </div>

            <a href="{{ route('competitions.create') }}" class="btn btn-primary btn-create">
                + Create New Competition
            </a>
        </header>

        <div class="competition-grid" id="competition-grid" aria-live="polite"></div>
    </div>
@endsection
