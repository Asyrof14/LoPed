@extends('layouts.app')

@section('title', 'Explore — LoPed')
@section('page', 'explore')

@section('content')
    <section class="hero container">
        <h1 class="hero-title">
            <span class="accent">Lo</span>mba <span class="accent">Pe</span>dia
        </h1>
        <p class="hero-subtitle">Search and WIN your Competition</p>
    </section>

    <section class="container" aria-label="Competition list">
        <div class="explore-toolbar hidden" id="explore-toolbar">
            <h2 id="explore-result-title">Hasil pencarian</h2>
            <span class="result-count" id="explore-result-count"></span>
        </div>

        <div class="competition-grid" id="competition-grid" aria-live="polite"></div>
    </section>
@endsection
